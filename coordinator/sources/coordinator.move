
/// Module: coordinator
module coordinator::coordinator{

    use std::string::{String};
    use iota::clock::{Clock};
    use akn_ontology::item::{ItemIRI};
    use coordinator::dossier::{Dossier}; //perchè in questo caso lo considero pubblico
    use coordinator::iter::{Iter};
    use convert::convert;

    //TODO: fix institution: when is it declared as address, where do I get that from?
    //create a new document, its representation and a new iter to track it
    public fun new_iter(ctx: &mut TxContext, clock: &Clock, opt_parent: Option<vector<address>>, 
                    opt_children: Option<vector<address>>, allowed_people: vector<address>,
                    alias: String, iniziativa: String, keynoter: address, classification: String, 
                    institution: address, akn_IRI: ItemIRI, status: String, opt_dossier: Option<Dossier>, 
                    info_stralcio: Option<vector<address>>, info_accorpamento: Option<vector<address>>){ 
        
        //zero: check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, 
                                                                                opt_dossier,
                                                                                info_stralcio, 
                                                                                info_accorpamento);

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
            opt_parent, 
            opt_children, 
            iter_addr
        );

        convert::new_event_on_coordinator(object::id_from_address(iter_addr), alias, akn_IRI, opt_parent);

    }

    //maybe just for tests?
    public fun create_simple_iter(ctx: &mut TxContext, clock: &Clock, allowed_people: vector<address>,
                    alias: String, iniziativa: String, keynoter: address, classification: String, 
                    institution: address, akn_IRI: ItemIRI, status: String){
        //zero: check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, option::none(), option::none(), option::none());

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
             option::none(), 
             option::none(), 
             iter_addr
        );
    }

    const EMissinReference : u64 = 748347;
    //update of the iter
    public fun insert_new_document_into_iter(ctx: &mut TxContext, clock: &Clock, iter: &mut Iter,
                    opt_parent: Option<vector<address>>, opt_children: Option<vector<address>>, 
                    allowed_people: vector<address>, alias: String, iniziativa: String, 
                    keynoter: address, classification: String, institution: address, 
                    akn_IRI: ItemIRI, status: String, opt_dossier: Option<Dossier>, 
                    info_stralcio: Option<vector<address>>, info_accorpamento: Option<vector<address>>){
        
        //assert has parent
        assert!(option::is_some_and!(&opt_parent, |v | v.length() > 0 ), EMissinReference);
        
        //check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, 
                                                                                opt_dossier,
                                                                                info_stralcio, 
                                                                                info_accorpamento);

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

        //add the DocsInfo into the iter
        coordinator::iter::add_doc(iter, info);
        //then wrapper
        coordinator::wrapper::new(
            ctx,
            legislative_doc, 
            allowed_people, 
            opt_parent, 
            opt_children, 
            coordinator::iter::get_address(iter)
        );

    }
}




