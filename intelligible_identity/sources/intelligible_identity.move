
/// Module: intelligible_identity
#[allow(unused_field)]
module intelligible_identity::intelligible_identity{
    use std::string::{String};

    public struct Identity has key, store{
        id: UID,
        institution: String,
    }

    
    public struct DIDDocument{ // defined following: https://docs.iota.org/references/iota-identity/iota-did-method-spec#anatomy-of-the-encoded-did-document
        document_type: vector<u8>, //ByteArray[3]
        version: u8,
        encoding: u8,
        payload: u16, //in realtà questo contiene: doc [contiene id (come did:0:0), verification method e authentication] e meta[contiene created updated]
    }

    //=== Contructors ===
    public fun new(ctx: &mut TxContext, institution_name: String) {
        let instance = Identity{
            id: object::new(ctx),
            institution: institution_name,
        };
        transfer::public_share_object(instance);
    }

    

    // === Getters ====
    public fun institution(identity : &Identity) : String{
        identity.institution
    }

    public fun get_address(identity : &Identity) : address {
        identity.id.to_address()
    }
}


// For Move coding conventions, see
// https://docs.iota.org/developer/iota-101/move-overview/conventions


