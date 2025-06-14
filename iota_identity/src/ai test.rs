use identity_iota::core::ToJson;
use identity_iota::did::DID;
use identity_iota::iota::IotaDocument;
use identity_iota::storage::JwkDocumentExt;
use identity_iota::storage::KeyType;
use identity_iota::storage::KeyIdStorage;
use identity_iota::storage::Storage;
use identity_iota::verification::jws::JwsAlgorithm;
use identity_iota::verification::MethodScope;
use identity_stronghold::Stronghold;

// Using iota-client for IOTA operations
use iota_client::api::GetAddressesOptions;
use iota_client::bee_message::address::Hrp;
use iota_client::crypto::keys::bip39;
use iota_client::secret::stronghold::StrongholdSecretManager;
use iota_client::secret::SecretManager;
use iota_client::Client;
use iota_client::ClientBuilder;
use reqwest;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::time::Duration;

// The endpoint of the IOTA testnet node to use.
static TESTNET_API_ENDPOINT: &str = "https://api.testnet.shimmer.network";
// Faucet endpoint for testnet
static TESTNET_FAUCET_ENDPOINT: &str = "https://faucet.testnet.shimmer.network/api/enqueue";

#[derive(Debug, Serialize, Deserialize)]
struct IdentityInfo {
    did: String,
    document: serde_json::Value,
    address: String,
    private_key: String,
    explorer_url: String,
}

async fn request_funds(address: &str) -> anyhow::Result<()> {
  // Creates an HTTP client
  let client = reqwest::Client::new();
  
  // Sends a request to the testnet faucet
  let response = client
      .post(TESTNET_FAUCET_ENDPOINT)
      .json(&serde_json::json!({
          "address": address, 
          "amount": 10000000  // Amount of test tokens to request
      }))
      .send()
      .await?;

  // Checks if the request was successful
  if !response.status().is_success() {
      anyhow::bail!("Failed to request funds: {}", response.text().await?);
  }

  println!("✅ Requested funds for address: {}", address);
  Ok(())
}

/// Get a client connected to the IOTA testnet
async fn get_testnet_client() -> anyhow::Result<Client> {
  // Creates a new IOTA client connected to the testnet
  let client = ClientBuilder::new()
      .with_node(TESTNET_API_ENDPOINT)?  // Primary node
      .with_primary_node(TESTNET_API_ENDPOINT, None)?  // Fallback node
      .finish()
      .await?;
  
  // Verifies the connection
  let network_info = client.get_network_info().await?;
  println!("Connected to network: {:?}", network_info.network_name);
  
  Ok(client)
}

/// Create a new identity with the given alias and optional controller
async fn create_identity(
    client: &Client,
    alias: &str,
    controller: Option<&IotaDocument>,
) -> anyhow::Result<(IotaDocument, String)> {
    // Create a new DID document for testnet
    let network_name = client.get_network_name().await?;
    let mut document = IotaDocument::new(&network_name);
    
    // Create storage for keys
    let stronghold = identity_stronghold::Stronghold::new("identity-db.stronghold".into())?;
    let storage = stronghold.create_store(
        "my_strong_password".as_bytes().to_vec(),
        None,
    ).await?;
    
    // Generate a verification method
    let key_id = storage
        .generate_method(
            document.id(),
            KeyType::new("Ed25519"),
            JwsAlgorithm::EdDSA,
            None,
            MethodScope::VerificationMethod,
        )
        .await?;
    
    // If this is a controlled identity, set the controller
    if let Some(controller_doc) = controller {
        document.set_controller(vec![controller_doc.id().clone()]);
    }
    
    // Generate or load mnemonic
    let mnemonic = if !tokio::fs::try_exists(format!("./testnet_{}.stronghold", alias)).await? {
        let mnemonic = bip39::wordlist::encode(
            &rand::random::<[u8; 32]>(),
            &bip39::wordlist::ENGLISH,
        )?;
        // Save the mnemonic securely
        tokio::fs::write(format!("./testnet_{}.mnemonic", alias), &mnemonic).await?;
        mnemonic
    } else {
        tokio::fs::read_to_string(format!("./testnet_{}.mnemonic", alias)).await?
    };
    
    // Create secret manager for address generation
    let secret_manager = SecretManager::Stronghold(
        StrongholdSecretManager::builder()
            .password("my_strong_password")
            .build()
            .unwrap()
    );
    
    // Store the mnemonic in the secret manager
    if let SecretManager::Stronghold(stronghold) = &secret_manager {
        stronghold.store_mnemonic(mnemonic).await?;
    }
    
    // Generate an address for funding
    let hrp = Hrp::try_from("rms")?;
    let addresses = secret_manager
        .generate_ed25519_addresses(
            GetAddressesOptions::default()
                .with_range(0..1)
                .with_bech32_hrp(hrp),
        )
        .await?;
    
    let address = addresses[0].clone();
    Ok((document, address))
}

async fn publish_did(
    client: &Client,
    document: IotaDocument,
    address: &str,
    alias: &str,
) -> anyhow::Result<IotaDocument> {
    // Create secret manager
    let secret_manager = SecretManager::Stronghold(
        StrongholdSecretManager::builder()
            .password("my_strong_password")
            .build()
            .unwrap()
    );
    
    // Request funds from faucet if needed
    request_funds(address).await?;
    tokio::time::sleep(Duration::from_secs(30)).await;
    
    // Create and publish the DID
    let alias_output = client
        .new_did_output(address, document, None)
        .await?;
    
    let document = client
        .publish_did_output(&secret_manager, alias_output)
        .await?;
    
    // Save the published document
    tokio::fs::write(
        format!("{}_did.json", alias),
        document.to_json_value()?.to_string(),
    )
    .await?;
    
    Ok(document)
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    println!("Connecting to IOTA testnet...");
    let client = get_testnet_client().await?;
    
    println!("Creating identity hierarchy on testnet...");
    
    // 1. Create Root Identity (Controller)
    println!("Creating Root Identity (Controller)...");
    let (root_doc, root_address) = create_identity(&client, "root", None).await?;
    let root_doc = publish_did(&client, root_doc, &root_address, "root").await?;
    
    println!("✅ Root Identity (Controller) created:");
    println!("DID: {}", root_doc.id());
    println!("Address: {}", root_address);
    println!("Explorer: https://explorer.shimmer.network/testnet/addr/{}", root_address);
    println!("Document: {:#}\n", root_doc.to_json_pretty()?);
    
    // 2. Create Issuer Identity (controlled by Root)
    println!("Creating Issuer Identity...");
    let (issuer_doc, issuer_address) = create_identity(&client, "issuer", Some(&root_doc)).await?;
    let issuer_doc = publish_did(&client, issuer_doc, &issuer_address, "issuer").await?;
    
    println!("✅ Issuer Identity created:");
    println!("DID: {}", issuer_doc.id());
    println!("Controller: {}", issuer_doc.controller().next().unwrap());
    println!("Address: {}", issuer_address);
    println!("Explorer: https://explorer.shimmer.network/testnet/addr/{}", issuer_address);
    println!("Document: {:#}\n", issuer_doc.to_json_pretty()?);
    
    // 3. Create Holder Identity (controlled by Root)
    println!("Creating Holder Identity...");
    let (holder_doc, holder_address) = create_identity(&client, "holder", Some(&root_doc)).await?;
    let holder_doc = publish_did(&client, holder_doc, &holder_address, "holder").await?;
    
    println!("✅ Holder Identity created:");
    println!("DID: {}", holder_doc.id());
    println!("Controller: {}", holder_doc.controller().next().unwrap());
    println!("Address: {}", holder_address);
    println!("Explorer: https://explorer.shimmer.network/testnet/addr/{}", holder_address);
    println!("Document: {:#}", holder_doc.to_json_pretty()?);
    
    // Save identities info to a file
    let identities = vec![
        ("root", root_doc, root_address),
        ("issuer", issuer_doc, issuer_address),
        ("holder", holder_doc, holder_address),
    ];
    
    let mut identity_map = HashMap::new();
    
    for (name, doc, address) in identities {
        let info = IdentityInfo {
            did: doc.id().to_string(),
            document: serde_json::from_str(&doc.to_json()?)?,
            address: address.clone(),
            private_key: format!("stored in testnet_{}.stronghold", name),
            explorer_url: format!("https://explorer.shimmer.network/testnet/addr/{}", address),
        };
        identity_map.insert(name.to_string(), info);
    }
    
    let identities_json = serde_json::to_string_pretty(&identity_map)?;
    std::fs::write("testnet_identities.json", &identities_json)?;
    println!("\n✅ Testnet identities saved to testnet_identities.json");
    
    Ok(())
}