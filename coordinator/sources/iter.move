/*
Vettore di documenti astratti

=> Documento astratto: ha alias, stato e data 
*/

module coordinator::iter{
    
    use coordinator::legislative_document::{DocsInfo};    
    use std::string::{String};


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
        object::id_address(iter)
    }

    //public fun get_iter_info() : vector

    public fun print_iter_as_string(iter: &Iter) : String {
        let mut i = 0;
        let tot_docs = iter.documents.length();
        let mut str = b"".to_string();
        while(i < tot_docs){
            str.append(iter.documents[i].get_alias());
            if(i!= (tot_docs-1)) str.append(b" - ".to_string());
            i= i+1;
        };

        str
    }

    //===Functions===
    public(package) fun add_doc(iter: &mut Iter, doc_info: DocsInfo){
        std::vector::push_back(&mut iter.documents, doc_info);

    }
}