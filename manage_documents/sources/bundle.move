
#[allow(lint(self_transfer), unused_use, unused_field)]
module manage_documents::bundle{

    use manage_documents::document::{Document, VisibleDoc};
    use std::string::{String};
    use iota_identity::identity::{Identity};

    public struct DocumentWrapper has key{
        id: UID,
        doc: Document,
        accessList: vector<address>,
    }

    // Create a new instance of a DocumentWrapper, given the 
    // vector of the addresses allowed to interact with the document
    public fun new_bundle(ctx: &mut TxContext, document: Document, people: &vector<Identity>){
        //confermato che siano di tipo identità creo un vettore di address per avere abilittà store
        let mut people_addresses = vector<address>[];
        let i = 0;
        let length = people.length();
        while(i < length){
            people_addresses.push_back(
                iota_identity::identity::id(
                    &people[i]
                    ).to_address());
        };
        //crea l'oggetto che li contiene
        let instance : DocumentWrapper = DocumentWrapper {
                    id: object::new(ctx),
                    doc: document,
                    accessList : people_addresses, 
        };


        //'pubblica' l'oggetto
        transfer::share_object(instance)
        
    }

   
    // == Getters ==
    public(package) fun get_doc(bundle: &DocumentWrapper) : &Document {
       &bundle.doc
    }

    public(package) fun get_visible(bundle: &DocumentWrapper) : VisibleDoc {
       manage_documents::document::to_visible(&bundle.doc)
       //Non posso ritornare la reference ma tutto il valore altrimenti il valore morirebbe qui
    }

    
    public(package) fun get_list(bundle: &DocumentWrapper) : vector<address>{
        bundle.accessList
    }

    // == Functions ==
    //check if person is within the allowed people list
    public fun is_allowed(bundle: &mut DocumentWrapper, person: &address): bool{
        let i=0;
        let lenght = bundle.accessList.length();
        while(i < lenght) {
            let singleId =  bundle.accessList.borrow(i);
            if (singleId == person) {
                return true
            }
        };
        return false
    }


}