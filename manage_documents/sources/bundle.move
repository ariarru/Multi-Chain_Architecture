#[allow(lint(self_transfer), unused_use, unused_field, unused_const)]
module manage_documents::bundle{

    use manage_documents::document::{Document, VisibleDoc};
    use std::string::{String};
    use iota_identity::identity::{Identity};

    const ENotAnIdentity : u64 = 999;

    public struct DocumentWrapper has key{
        id: UID,
        doc: Document,
        accessList: vector<address>,
        parent: Option<address>
    }

    // Create a new instance of a DocumentWrapper, given the 
    // vector of the addresses allowed to interact with the document
    public fun new_bundle(ctx: &mut TxContext, document: Document, 
                          people: vector<address>, doc_parent: Option<address>){
        //TODO: verify - I am not sure we can create a vector of Identities
        //maybe I could create an intelligible_identities just to wrap the identities? or like an extension for them?
        /*let mut people_addresses = vector<address>[];
            let mut i = 0;
            let length = people.length();
            while(i < length){
                people_addresses.push_back(check_identity(&people[i]));
                i = i+1;
            };*/
        //crea una funzione dentro il modulo dell'identità che 
        // prende in input una identità e mi ritorna una vecmap con 
        // una sorta di tag che mi permette di definire che quella sia la 
        // giusta identità,
        // poi invio a questa funzione il vettore di quella struct
        // e qui salvo solo gli address
        /*
        TODO: verify if the implementation before is correct
        let mut people_addresses = vector<address>[];
        let mut i = 0;
        let length = people.length();
        while(i < length){
            people_addresses.push_back(
                people[i]);
            i = i+1;
        };
        */
        
        let instance : DocumentWrapper = DocumentWrapper {
                    id: object::new(ctx),
                    doc: document,
                    accessList : people, 
                    parent: doc_parent
        };
        
        transfer::share_object(instance)
    }
   
    // == Getters ==
    public(package) fun get_doc(bundle: &DocumentWrapper) : &Document {
       &bundle.doc
    }

    public(package) fun get_visible(bundle: &DocumentWrapper) : VisibleDoc {
       manage_documents::document::to_visible(&bundle.doc, *bundle.parent.borrow_with_default(&@0x0))
    }

    
    public(package) fun get_list(bundle: &DocumentWrapper) : vector<address>{
        bundle.accessList
    }

    //get reference to previous version of DocumentWrapper
    public(package) fun get_ref(dw: &DocumentWrapper) : address {
       let dw_uid = object::borrow_id(dw);
       object::id_to_address(dw_uid)
    }

/*
    fun check_identity(id: &Identity) : address {
        let id_id =object::borrow_id(id);
        object::id_to_address(id_id)
    }
*/
    // == Functions ==
    //check if person is within the allowed people list
    public fun is_allowed(bundle: &mut DocumentWrapper, person: &address): bool{
        return std::vector::contains(&bundle.accessList, person)
    }


}