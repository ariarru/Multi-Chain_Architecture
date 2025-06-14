
/// Module: intelligible_identity
#[allow(unused_field)]
module intelligible_identity::intelligible_identity{
    use iota::clock::Clock;
    use std::string::{String};
    use intelligible_identity::did_move::{DID};


    //=== Contructors ===
    public fun new(did_address: String, clock: &Clock, ctx: &mut TxContext): ID{
        let did_doc : DID = intelligible_identity::did_move::new_from_address(did_address);
        iota_identity::identity::new(
            option::some(std::bcs::to_bytes(&did_doc)), 
            clock,
            ctx
        )
    }
}
    
    


// For Move coding conventions, see
// https://docs.iota.org/developer/iota-101/move-overview/conventions


