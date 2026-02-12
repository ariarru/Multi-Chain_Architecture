
/// Module: coordinator
module coordinator::coordinator{

    use std::string::{String};
    use iota::clock::{Clock};
    use coordinator::dossier::{Dossier}; //perchè in questo caso lo considero pubblico
    use coordinator::iter::{Iter};
    use convert::convert;
    use iota::vec_map::{VecMap};

    //TODO: fix institution: when is it declared as address, where do I get that from?
    //create a new document, its representation and a new iter to track it
    public fun new_iter(ctx: &mut TxContext, clock: &Clock, opt_parent: Option<vector<address>>, 
                    opt_children: Option<vector<address>>, allowed_people: vector<address>,
                    alias: String, document_hash: vector<u8>,
                    iniziativa: String, keynoter: address, classification: String, 
                    institution: address, 
                    work_info: &mut VecMap<String, String>, expr_info: &mut VecMap<String, String>,
                    status: String, opt_dossier: Option<Dossier>, 
                    info_stralcio: Option<vector<address>>, info_accorpamento: Option<vector<address>>){ 
        
        //zero: check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, 
                                                                                opt_dossier,
                                                                                info_stralcio, 
                                                                                info_accorpamento);
        //compoents for akn iri
        let work = akn_ontology::work::new_from_vecmap(work_info);
        let expression = akn_ontology::expression::new_from_vecmap(expr_info);

        
        //first build Legislative Doc
        let legislative_doc = coordinator::legislative_document::new(
            ctx, 
            alias,
            clock.timestamp_ms(),
            document_hash,
            iniziativa,
            keynoter,
            classification,
            institution,
            work,
            expression,
            status_enum);

        //then DocsInfo
        let info = coordinator::legislative_document::new_docs_info_from_legislative_document(&legislative_doc);
        //then iter
        let iter_addr : address = coordinator::iter::new(ctx, info);

        //get the IRI
        let akn_IRI = legislative_doc.akn_IRI();

        //then wrapper
        coordinator::wrapper::new(
            ctx,
            legislative_doc, 
            allowed_people, 
            opt_parent, 
            opt_children, 
            iter_addr
        );

        convert::new_event_on_coordinator(object::id_from_address(iter_addr), 
                                        alias, 
                                        akn_IRI, 
                                        opt_parent);

    }

    //mainly for tests
    public fun new_simple_iter(ctx: &mut TxContext, clock: &Clock, allowed_people: vector<address>,
                    opt_parent: Option<vector<address>>,
                    alias: String, document_hash: vector<u8>,
                    iniziativa: String, keynoter: address, classification: String, 
                    institution: address, 
                    work_info: &mut VecMap<String, String>, expr_info: &mut VecMap<String, String>,
                    status: String){ 
        
        //zero: check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, 
                                                                                option::none(),
                                                                                option::none(), 
                                                                                option::none());
        //compoents for akn iri
        let work = akn_ontology::work::new_from_vecmap(work_info);
        let expression = akn_ontology::expression::new_from_vecmap(expr_info);

        
        //first build Legislative Doc
        let legislative_doc = coordinator::legislative_document::new(
            ctx, 
            alias,
            clock.timestamp_ms(),
            document_hash,
            iniziativa,
            keynoter,
            classification,
            institution,
            work,
            expression,
            status_enum);

        //then DocsInfo
        let info = coordinator::legislative_document::new_docs_info_from_legislative_document(&legislative_doc);
        //then iter
        let iter_addr : address = coordinator::iter::new(ctx, info);

        //get the IRI
        let akn_IRI = legislative_doc.akn_IRI();

        //then wrapper
        coordinator::wrapper::new(
            ctx,
            legislative_doc, 
            allowed_people, 
            opt_parent, 
            option::none(), 
            iter_addr
        );

        convert::new_event_on_coordinator(object::id_from_address(iter_addr), 
                                        alias, 
                                        akn_IRI, 
                                        opt_parent);

    }


    const EMissinReference : u64 = 748347;
    //update of the iter
    public fun insert_new_document_into_iter(ctx: &mut TxContext, clock: &Clock, iter: &mut Iter,
                    opt_parent: Option<vector<address>>, opt_children: Option<vector<address>>, 
                    allowed_people: vector<address>, alias: String, new_doc_hash: vector<u8>,
                    iniziativa: String, 
                    keynoter: address, classification: String, institution: address, 
                    work_info: &mut VecMap<String, String>, expr_info: &mut VecMap<String, String>,
                    status: String, opt_dossier: Option<Dossier>, 
                    info_stralcio: Option<vector<address>>, info_accorpamento: Option<vector<address>>){
        
        //assert has parent
        assert!(option::is_some_and!(&opt_parent, |v | v.length() > 0 ), EMissinReference);

        //TODO: insert check for authority -> might have problem with bridge
        
        //check status string and convert to Status enum
        let status_enum = coordinator::legislative_document::status_from_string(status, 
                                                                                opt_dossier,
                                                                                info_stralcio, 
                                                                                info_accorpamento);
        //compoents for akn iri
        let work = akn_ontology::work::new_from_vecmap(work_info);
        let expression = akn_ontology::expression::new_from_vecmap(expr_info);

        //first build Legislative Doc
        let legislative_doc = coordinator::legislative_document::new(
            ctx, 
            alias,
            clock.timestamp_ms(),
            new_doc_hash,
            iniziativa,
            keynoter,
            classification,
            institution,
            work,
            expression,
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




