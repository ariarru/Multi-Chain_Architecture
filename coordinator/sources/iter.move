/*
Vettore di documenti astratti

=> Documento astratto: ha alias, stato e data 
*/

module coordinator::iter{
    
    use coordinator::legislative_document::{DocsInfo};

    public struct Iter has key{
        id: UID,
        documents: vector<DocsInfo>
    }
    
    //===Constructor====
    public fun new(ctx: &mut TxContext, first: DocsInfo): address{      
        let instance = Iter {
            id: object::new(ctx),
            documents: vector[first]
        };
        let ref = get_address(&instance);
        transfer::share_object(instance);
        ref
    }


    //====Getters====
    public(package) fun get_address(iter: &Iter): address {
         let id =object::borrow_id(iter);
        object::id_to_address(id)
    }
}