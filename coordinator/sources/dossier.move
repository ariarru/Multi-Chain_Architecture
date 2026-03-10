//Dossier as documents
#[allow(unused_field)]
module coordinator::dossier{
    
    public struct DossierWrapper has key, store{
        id: UID,
        dossier: Dossier,
        allowed: vector<address>,
    }
    //sottospecie di Document Wrapper
    public struct Dossier has copy, store, drop{
        document_hash: vector<u8>,
    }

    
    public fun new(hash: vector<u8>) : Dossier{
        Dossier { document_hash: hash }
    }

    public fun new_with_wrap(ctx: &mut TxContext, hash: vector<u8>, people: vector<address>) : DossierWrapper{
        DossierWrapper {
            id: object::new(ctx),
            dossier : new(hash),
            allowed : people,
        }
    }
}