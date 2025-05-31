use anyhow::Context;
use identity_iota::core::ToJson;
use identity_iota::core::Url;
use identity_iota::crypto::KeyPair;
use identity_iota::did::DID;
use identity_iota::iota::IotaClientExt;
use identity_iota::iota::IotaDocument;
use identity_iota::iota::IotaIdentityClientExt;
use identity_iota::storage::JwkDocumentExt;
use identity_iota::storage::JwkStorage;
use identity_iota::storage::KeyIdStorage;
use identity_iota::storage::Storage;
use identity_iota::verification::jws::JwsAlgorithm;
use identity_stronghold::StrongholdStorage;
use identity_iota::verification::MethodScope;
use iota_sdk::client::api::GetAddressesOptions;
use iota_sdk::client::secret::SecretManager;
use iota_sdk::client::Client;
use iota_sdk::crypto::keys::bip39;
use iota_sdk::types::block::address::Bech32Address;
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
  let client = Client::builder()
      .with_node(TESTNET_API_ENDPOINT)?  // Primary node
      .with_primary_node(TESTNET_API_ENDPOINT, None)?  // Fallback node
      .finish()
      .await?;
  
  // Verifies the connection
  let network_info = client.get_network_info().await?;
  println!("Connected to network: {}", network_info.network_name);
  
  Ok(client)
}

/// Create a new identity with the given alias and optional controller
async fn create_identity(
  client: &Client,              // IOTA client
  alias: &str,                  // Human-readable name
  controller: Option<&IotaDocument>, // Optional parent identity
) -> anyhow::Result<(IotaDocument, String)> {
    // Create storage for keys
    let storage = Storage::new(JwkStorage::new(), KeyIdStorage::new());
    
    // Create a new DID document for testnet
    let network_name = client.network_name().await?;
    let mut document = IotaDocument::new(&network_name);
    
    // Generate a verification method
    let fragment = document
        .generate_method(
            &storage,
            JwkStorage::ED25519_KEY_TYPE,
            JwsAlgorithm::EdDSA,
            None,
            MethodScope::VerificationMethod,
        )
        .await?;
    
    // If this is a controlled identity, set the controller
    if let Some(controller_doc) = controller {
        let controller_id = controller_doc.id().clone();
        document.set_controller(controller_id);
        
        // Create a verification relationship with the controller
        document.attach_method_relationship(
            document.id().to_url().join("#").unwrap().join(&fragment).unwrap(),
            identity_iota::verification::MethodRelationship::Authentication,
        )?;
    }
    
    // Get the first address for funding
    let secret_manager = SecretManager::Stronghold(
        StrongholdSecretManager::builder()
            .password(alias)
            .build(format!("./testnet_{}.stronghold", alias))?,
    );
    
    if !tokio::fs::try_exists(format!("./testnet_{}.stronghold", alias)).await? {
        let mnemonic = bip39::wordlist::encode(
            &rand::random::<[u8; 32]>(),
            &bip39::wordlist::ENGLISH,
        )?;
        if let SecretManager::Stronghold(stronghold) = &secret_manager {
            stronghold.store_mnemonic(mnemonic).await?;
        }
    }
    
    let addresses = secret_manager
        .generate_ed25519_addresses(
            GetAddressesOptions::default()
                .with_range(0..1)
                .with_bech32_hrp("rms".to_string()), // Testnet HRP
        )
        .await?;
    
    let address = addresses[0].to_string();
    
    Ok((document, address))
}

/// Publish a DID document to the testnet
async fn publish_did(
  client: &Client,           // IOTA client
  document: IotaDocument,    // DID document to publish
  address: &str,             // Funding address
  alias: &str,               // Identity alias
) -> anyhow::Result<IotaDocument> {
  // Load the secret manager
  let secret_manager = SecretManager::Stronghold(
      StrongholdSecretManager::builder()
          .password(alias)
          .build(format!("./testnet_{}.stronghold", alias))?,
  );
  
  // Get test tokens from faucet
  request_funds(address).await?;
  tokio::time::sleep(Duration::from_secs(30)).await;
  
  // Create and publish the DID
  let alias_output = client
      .new_did_output(address, document, None)
      .await?;
  
  let document = client
      .publish_did_output(&secret_manager, alias_output)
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