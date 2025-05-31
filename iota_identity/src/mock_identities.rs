///Verifiable Credentials

use identity_iota::credential::{Credential, CredentialBuilder, Subject};

//questo è il soggetto
let subject = Subject::from_json_value(serde_json::json!({
    "id": "did:iota:507265736964656E74654D6174746172656C6C6141646D696E5265707562626C",
    "name": "Mattarella",
    "degree": "Presidente della Repubblica Italiana"
}))?;

//crea la VC
let credential = CredentialBuilder::default()
    .issuer(document.id().clone())
    .type_("UniversityDegreeCredential")
    .subject(subject)
    .non
    .build()?;

// Firma la VC
let signed_credential = document.sign_data(&credential, &keypair.private())?;

println!("Verifiable Credential: {:?}", signed_credential);
