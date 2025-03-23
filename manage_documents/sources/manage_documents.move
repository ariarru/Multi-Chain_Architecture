
/// Module: manage_documents
#[allow(unused_use, unused_variable)]
module manage_documents::manage_documents {

    use std::string::{String};
    use manage_documents::document::{Document};
    use manage_documents::identity::{AllowedList}; 

    //non dovrebbe servire una init function perchè viene eseguita 
    //solo al momento della pubblicazione del package

    //get access to the doc
    public fun request_access_doc(doc: &Document, ctx: &mut TxContext): bool{
        //check that the sender is allowed
        let sender = tx_context::sender(ctx);

        //CASO SUPER BASE
        //controllo che il sender sia parte di una lista che creo qui e ora     
        let allowedList = manage_documents::identity::create_new_list(vector[@0xA71C3, @0xB0B]);

        assert!(manage_documents::identity::is_in(&allowedList, &sender));
        return true
    }

    public fun request_doc_body(doc: &Document, ctx: &mut TxContext): String {
        let sender = tx_context::sender(ctx);

        //CASO SUPER BASE
        //controllo che il sender sia parte di una lista che creo qui e ora     
        let allowedList = manage_documents::identity::create_new_list(vector[@0xA71C3, @0xB0B]);

        //Zero Trust Policy
        assert!(manage_documents::identity::is_in(&allowedList, &sender));

        return doc.body()
    }

    //to edit check if the sender is in AllowedList of the document

    //to save check if the sender is in the allowed list of the document
    public fun save_edits(parent_doc: &mut Document, ctx: &mut TxContext, ){
        //prendo colui che vuole invocare il metodo
        let author = tx_context::sender(ctx);

        //CASO SUPER BASE
        //controllo che il sender sia parte di una lista che creo qui e ora     
        let allowedList = manage_documents::identity::create_new_list(vector[@0xA71C3, @0xB0B]);
        
        //controllo che sia autorizzato
        //Zero Trust Policy
        assert!(manage_documents::identity::is_in(&allowedList, &author));

        //se tutto ok allora ?     
        //accetto le modifiche??
        //che succ??, da dove prendo le modifiche? child_doc??? mi faccio passare due documenti?
        //dovrei creare nuovo doc con author quello nuovo?
        
    }


    
}

