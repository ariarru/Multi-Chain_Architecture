
#[allow(lint(self_transfer), unused_use, unused_field)]
module passing::shared_bundle{

    use manage_documents::ddl::{Document, VisibleDoc};
    use intelligible_identity::intelligible_identity::{Identity};
    use std::string::{String};

    public struct SharedWrapper has key{
        id: UID,
        doc: Document,
        accessList: vector<Identity>,
        metadati: String //bho
    }

    // Create a new instance of a DocumentWrapper, given the 
    // vector of the addresses allowed to interact with the document
    public fun new_bundle(ctx: &mut TxContext, document: Document, people: vector<Identity>) {
        let handle_meta = b"TODO: capire come giocare con le Stringhe".to_string();
        //crea l'oggetto che li contiene
        let instance : SharedWrapper = SharedWrapper {
                    id: object::new(ctx),
                    doc: document,
                    accessList : people, 
                    metadati: handle_meta,
        };    
        //'pubblica' l'oggetto
        transfer::share_object(instance) //THIS CANNOT EXISTS, perchè se diventa pubblica tutti lo vedono
        
    }

   
    // == Getters ==
    public(package) fun get_doc(shared_bundle: &SharedWrapper) : &Document {
       &shared_bundle.doc
    }

    public(package) fun get_visible(shared_bundle: &SharedWrapper) : VisibleDoc {
       manage_documents::ddl::to_visible(&shared_bundle.doc)
    }

    // == Functions ==
    //check if person is within the allowed people list
    public fun is_allowed(shared_bundle: &mut SharedWrapper, person: &address): bool{
        let i=0;
        let lenght = shared_bundle.accessList.length();
        while(i < lenght) {
            let singleId =  shared_bundle.accessList.borrow(i);
            if (singleId.get_address() == person) {
                return true
            }
        };
        return false
    }

}