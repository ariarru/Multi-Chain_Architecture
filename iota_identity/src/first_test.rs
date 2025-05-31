
use identity_iota::client::Client;
use identity_iota::crypto::KeyPair;
use identity_iota::did::MethodScope;
use identity_iota::iota_core::IotaDID;
use identity_iota::iota_core::IotaDocument;
use identity_iota::iota_core::IotaVerificationMethod;
use identity_iota::client::ClientBuilder;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Genera una coppia di chiavi
    let keypair = KeyPair::new(identity_iota::crypto::KeyType::Ed25519)?;

    // Create an IOTA DID from the public key bytes
    let public_bytes = keypair.public().as_ref();
    // Crea un DID IOTA
    let did = IotaDID::new(public_bytes)?;

    // Crea un documento DID
    let mut document = IotaDocument::new(&keypair)?;

    // Aggiunge un metodo di verifica
    let method = IotaVerificationMethod::new(
        did.clone(),
        keypair.type_(),
        keypair.public(),
        std::str::from_utf8(b"https://example.com/keys/1")?,
    )?;
    document.insert_method(method, MethodScope::VerificationMethod)?;

    // Initialize the IOTA client
    let client: Client = ClientBuilder::new()
        .node("https://api.testnet.shimmer.network/v2")?  // Updated to include v2 endpoint
        .build()
        .await?;

    
    // Pubblica il documento DID sulla rete
    let receipt = client.publish_document(&document).await?;

    println!("DID pubblicato: {}", document.id());
    println!("Receipt: {:?}", receipt);

    Ok(())
}

