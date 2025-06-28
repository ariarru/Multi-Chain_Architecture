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
    }

    // Create a new instance of a DocumentWrapper, given the 
    // vector of the addresses allowed to interact with the document
    public fun new_bundle(ctx: &mut TxContext, document: Document, people: &vector<address>){
        //TODO: assert vector contains only Identity addresses
        /*
            
            let mut people_addresses = vector<address>[];
            let mut i = 0;
            let length = people.length();
            while(i < length){
                assert(is_iota_identity(people[i]), ENotAnIdentity)
                people_addresses.push_back(
                    iota_identity::identity::id(
                        &people[i]
                        ).to_address());
                i = i+1;
            };
        */
        let mut people_addresses = vector<address>[];
        let mut i = 0;
        let length = people.length();
        while(i < length){
            people_addresses.push_back(
                people[i]);
            i = i+1;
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
        return std::vector::contains(&bundle.accessList, person)
    }


}