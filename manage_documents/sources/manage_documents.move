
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
        manage_documents::document::is_owner(doc, &sender);
        return true
    }

    public fun request_doc_body(doc: &Document, ctx: &mut TxContext): String {
        let sender = tx_context::sender(ctx);
        manage_documents::document::is_owner(doc, &sender);
        return doc.body()
    }

    //to edit check if the sender is in AllowedList of the document

    //to save check if the sender is in the allowed list of the document
    public fun save_edits(parent_doc: &mut Document, ctx: &mut TxContext){
        //prendo colui che vuole invocare il metodo
        let author = tx_context::sender(ctx);
        //controllo che sia autorizzato
        manage_documents::document::is_owner(parent_doc, &author);
        //se tutto ok allora ?
        //accetto le modifiche??
        //che succ??, da dove prendo le modifiche? child_doc??? mi faccio passare due documenti?
        //dovrei creare nuovo doc con author quello nuovo?
        manage_documents::document::save_doc( parent_doc); 

    }


    
}

