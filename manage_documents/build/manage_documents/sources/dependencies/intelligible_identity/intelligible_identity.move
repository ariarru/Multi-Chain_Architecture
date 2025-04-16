
/// Module: intelligible_identity
module intelligible_identity::intelligible_identity{
    use std::string::{String};

    public struct Identity has key, store{
        id: UID,
        institution: String,
    }

    public fun new(ctx: &mut TxContext, institution_name: String) : Identity{
        return Identity{
            id: object::new(ctx),
            institution: institution_name,
        }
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


