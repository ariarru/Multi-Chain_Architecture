/*
Super Dump file
-> non si installano le dipendency di iota identity nel Move.toml -forse serve subdir?
-> wasm non si installa perchè il comando npm install @iota/identity-wasm@alpha dà errore
*/


//rchiedo fondi per 
request_funds(&sender_address).await?;

//create the DID Document, at its bare minimum
let mut unpublished: IotaDocument = IotaDocument::new(identity_client.network());
let verification_method_fragment = unpublished
  .generate_method(
    storage,
    JwkMemStore::ED25519_KEY_TYPE,
    JwsAlgorithm::EdDSA,
    None,
    MethodScope::VerificationMethod,
  )
  .await?; //At this point, the DID itself is unknown since the Identity object is not published yet and thus there's no ID for it.

//create an identity object
let document = identity_client
  .publish_did_document(unpublished)
  .execute_with_gas(TEST_GAS_BUDGET, identity_client)
  .await?
  .output;

//https://github.com/iotaledger/identity.rs/blob/v1.6.0-alpha/examples/0_basic/0_create_did.rs
