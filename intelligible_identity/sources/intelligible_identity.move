
/// Module: intelligible_identity
#[allow(unused_field)]
module intelligible_identity::intelligible_identity{
    use iota::clock::Clock;
    use std::string::{String};
    use intelligible_identity::did_move::{DID};

    //necessary wrap to interact with the bundle 
    public struct MoveIdentity {
        did: ID,
    }

    //=== Contructors ===
    //constructor for admin identies
    public fun new(did_address: String, clock: &Clock, ctx: &mut TxContext): MoveIdentity{
        let did_doc : DID = intelligible_identity::did_move::new_from_address(did_address);
        let did = iota_identity::identity::new(
            option::some(std::bcs::to_bytes(&did_doc)), 
            clock,
            ctx
        );
        MoveIdentity{ did }
    }

    //constructor for controlled identities
    public fun new_controlled(did_address: String, clock: &Clock, ctx: &mut TxContext): ID{
        let did_doc : DID = intelligible_identity::did_move::new_from_address(did_address);
        iota_identity::identity::new_with_controller(
            option::some(std::bcs::to_bytes(&did_doc)), 
            tx_context::sender(ctx), //restricting power
            true, 
            clock, 
            ctx)
    }
}
    
    


// For Move coding conventions, see
// https://docs.iota.org/developer/iota-101/move-overview/conventions


