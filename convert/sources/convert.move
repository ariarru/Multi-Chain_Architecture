
/// Interface to convert documents into wanted format
/// Basic implementation
module convert::convert{

   // use coordinator::legislative_document::{LegislativeDocument};
   // use coordinator::wrapper::{Wrapper};
    use akn_ontology::item::{ItemIRI};
    use std::string::{String};
    use iota::event;

    //From coordinator -> manage_documents
    public struct ToFirstLayer has copy, drop{
        alias: String,
        akn: ItemIRI,
        parent: Option<address>,

    }
    public struct DocumentLoadEvent has copy, drop {
        iter_id: ID,
        data: ToFirstLayer,
    }

    //specific function to send document from coordinator to 
    //first layer
    public fun new_event_on_coordinator(id: ID, alias: String, iri: ItemIRI, opt_parent: Option<vector<address>>){
        let mut p = option::none<address>();

        if(opt_parent.borrow().length() > 1){
            //se risultato di accorpamento, mettere address di iter
            p= option::some(object::id_to_address(&id));
        }
        else if(opt_parent.borrow().length() > 0){
            p = option::some(opt_parent.borrow()[0]);
        };

        //gestione dati per GraphQL
        event::emit(DocumentLoadEvent{
            iter_id: id,
            data: ToFirstLayer {
                alias: alias,
                akn: iri,
                parent: p,
            }
        });
    }

    //From manage_documents -> coordinator
    //info utili e necessarie per fun 
     public struct ToSecondLayer has copy, drop{
        alias: String,
        akn: ItemIRI,
        parent: Option<address>,

    }
    public struct DocumentSendEvent has copy, drop {
        iter_id: ID,
        data: ToFirstLayer,
    }

    public fun signal_doc_to_coordinator(){
        //gestione dati per GraphQL
        //event::emit(); //TODO: implement
    }

}


