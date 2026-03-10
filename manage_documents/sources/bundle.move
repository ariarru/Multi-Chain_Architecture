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
        
        //TODO: insert off-chain check each address is type Identity
        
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