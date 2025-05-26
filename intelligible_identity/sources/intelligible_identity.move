
/// Module: intelligible_identity
#[allow(unused_field)]
module intelligible_identity::intelligible_identity{
    use std::string::{String};
    use intelligible_identity::did_move::{DIDDocument};

    public struct Identity has key, store{
        id: UID,
        institution: String,
        did_document : DIDDocument,
        
    }


    //=== Contructors ===
    public fun new(ctx: &mut TxContext, institution_name: String) {
        let doc = intelligible_identity::did_move::new_doc();
        let instance = Identity{
            id: object::new(ctx),
            institution: institution_name,
            did_document: doc,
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


