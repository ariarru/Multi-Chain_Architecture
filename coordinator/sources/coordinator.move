
/// Module: coordinator
module coordinator::coordinator{

    use std::string::{String};
    use iota::clock::{Clock};
    use akn_ontology::item::{ItemIRI};
    use coordinator::dossier::{Dossier}; //perchè in questo caso lo considero pubblico


    //TODO: fix institution: when is it declared as address, where do I get that from?
    public fun create_iter(ctx: &mut TxContext, clock: &Clock, parent: Option<vector<address>>, 
                    children: Option<vector<address>>, allowed_people: vector<address>,
                    alias: String, iniziativa: String, keynoter: address, classification: String, 
                    institution: address, akn_IRI: ItemIRI, status: String, dossier: Option<Dossier>, 
                    stralcio: Option<vector<address>>, accorpamento: Option<vector<address>>){ 
        
        //zero: check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::from_string(status, dossier, stralcio, accorpamento);

        //first build Legislative Doc
        let legislative_doc = coordinator::legislative_document::new(
            ctx, 
            alias,
            clock.timestamp_ms(),
            iniziativa,
             keynoter,
             classification,
             institution,
             akn_IRI,
             status_enum);

        //then DocsInfo
        let info = coordinator::legislative_document::new_docs_info_from_legislative_document(&legislative_doc);
        //then iter
        let iter_addr : address = coordinator::iter::new(ctx, info);

        //then wrapper
        coordinator::wrapper::new(
            ctx,
        legislative_doc, 
            allowed_people, 
             parent, 
             children, 
             iter_addr
        );
    

        

    }
}




