
/// Module: public_iter. Vettore di puntatori a documenti ufficiali
/// TODO: inserire controlli autorizzazione sender?
module publication::public_iter{

    use std::string::{String};

    //può contenere riferimenti a diverse tipologie di documenti
    //non uso il riferimento all'address ma gli passo la proprietà dell'indirizzo
    public struct PublicIter has key {
        id: UID,
        documents: vector<address>,  
    }

    //===Constructor====
    public fun new(ctx: &mut TxContext, first_doc: address){
        let item_id = object::new(ctx);

        //it is a shared object
        transfer::share_object(PublicIter {
            id: item_id,
            documents: vector::singleton<address>(first_doc),
        });
    }

    //== Getters ==
    public fun get_documents(iter: &PublicIter) : &vector<address> {
       &iter.documents
    }

    //== Functions ==
    public fun add_document(iter: &mut PublicIter, doc: address): bool{
        if (std::vector::contains(&iter.documents, &doc)) {
            return false
        };
        iter.documents.push_back(doc);
        return true
    }

    public fun remove_document(iter: &mut PublicIter, doc: address): bool {
        if (!std::vector::contains(&iter.documents, &doc)) {
            return false
        };
        let (result, index) = std::vector::index_of(&iter.documents, &doc);
        if (!result) {
            return false
        };
        iter.documents.remove(index);
        return true
    }

}