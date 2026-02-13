
/// Module: manage_documents
/// Lettura e salvataggio delle nuove versioni del DDL (contenuto del document wrapper)
#[allow(unused_use, unused_variable, unused_const)]
module manage_documents::manage_documents {

    use std::string::{String};
    use iota::clock::{Clock};
    use manage_documents::document::{VisibleDoc};
    use manage_documents::bundle::{DocumentWrapper}; 
    use iota_identity::identity::{Identity};
    use akn_ontology::item::{ItemIRI};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};
    use iota::vec_map::{VecMap};
    use convert::convert;

    const EAccessNotAllowed: u64 = 401;
    const EWrongDocImplementation : u64 = 405;

    // == Create a new Document ==
    public fun create_document(clock: &Clock, 
                            document_hash: vector<u8>,
                            allowed_people : vector<address>,
                            alias: String,
                            work_properties: &mut VecMap<String, String>,
                            expression_properties: &mut VecMap<String, String>,
                            ctx : &mut TxContext
                            ){

        let doc = manage_documents::document::new( 
            alias, 
            document_hash, 
            akn_ontology::work::new_from_vecmap(work_properties), 
            akn_ontology::expression::new_from_vecmap(expression_properties),
            ctx);

        //create and share bundle
        manage_documents::bundle::new_bundle(
            ctx, 
            doc, 
            allowed_people,
            option::none());
        
    }

    // ==== Getters - Request access =========
    //check access to the doc
    public fun request_access_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): bool{
        //check that the sender is allowed
        let sender = tx_context::sender(ctx);
        if(manage_documents::bundle::is_allowed(docWrapper, &sender)){
            return true
        };
        return false 
    }

    //request to obtain the document
    public fun request_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): VisibleDoc {
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::bundle::is_allowed(docWrapper, &sender), EAccessNotAllowed);
        manage_documents::bundle::get_visible(docWrapper)    
    }

    //====Functions to create new documents =====
    // Save the new version of the document, within the same iter
    /// new body and new url are owned completely by the function
    public fun save_new_version(parent_doc: &mut DocumentWrapper,  
                                people: vector<address>, //Bundle info
                                document_hash: vector<u8>, new_alias: Option<String>, //Document info
                                country_name : String,  type_of_doc: String, clock: &Clock, //Work info
                                expression_properties: &mut VecMap<String, String>, //Expression info
                                ctx: &mut TxContext){ 
        
        //prendo colui che vuole invocare il metodo
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::bundle::is_allowed(parent_doc, &sender), EAccessNotAllowed);
        //get ref old version
        let old_doc = parent_doc.get_doc();

        //build components for new akn item
        let mut workIRI = akn_ontology::work::new(
            country_name, 
            type_of_doc, 
            clock.timestamp_ms());
        
        
        let expressionIRI = akn_ontology::expression::new_from_vecmap(expression_properties);

        //check for Optional new alias
        let mut identifier = old_doc.alias();
        if(new_alias.is_some()) identifier = *new_alias.borrow();

        //need to update the work then
        if(utils::myutils::contains(&identifier, 35)) {
            //means it has -
            akn_ontology::work::set_distinctive_name(identifier, &mut workIRI);
        }else {
            //means it has a simple number
            let num = utils::myutils::split(identifier, 46); 
            let alias_num = std::u64::try_as_u16(utils::myutils::string_to_u64(&num[1]).extract());

            akn_ontology::work::set_distinctive_number(*alias_num.borrow(), &mut workIRI)
        };

        let new_doc = manage_documents::document::new_version(
            identifier,
            document_hash,
            workIRI,
            expressionIRI,
            ctx
        );    
        //se tutto ok allora creo nuovo wrapper
        manage_documents::bundle::new_bundle(
        ctx,
        new_doc, 
        people,
        option::some(manage_documents::bundle::get_ref(parent_doc)));
 
    }

    //Using vecmap for more efficiency
    public fun save_new_version_with_vecmap(parent_doc: &mut DocumentWrapper,  
                                people: vector<address>, //Bundle info
                                document_hash: vector<u8>, new_alias: Option<String>, //Document info
                                work_properties: &mut VecMap<String, String>, //Work info
                                clock: &Clock, 
                                expression_properties: &mut VecMap<String, String>, //Expression info
                                ctx: &mut TxContext){ 
        
        //prendo colui che vuole invocare il metodo
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::bundle::is_allowed(parent_doc, &sender), EAccessNotAllowed);
        //get ref old version
        let old_doc = parent_doc.get_doc();

        //build components for new akn item
        let workIRI = akn_ontology::work::new_from_vecmap(work_properties);
        let expressionIRI = akn_ontology::expression::new_from_vecmap(expression_properties);

        //check for Optional new alias
        let mut identifier = old_doc.alias();
        if(new_alias.is_some()) identifier = *new_alias.borrow();

        let new_doc = manage_documents::document::new_version(
            identifier,
            document_hash,
            workIRI,
            expressionIRI,
            ctx
        );    
        //se tutto ok allora creo nuovo wrapper
        manage_documents::bundle::new_bundle(
        ctx,
        new_doc, 
        people,
        option::some(manage_documents::bundle::get_ref(parent_doc)));
 
    }

    //Send the document to the second layer
    public fun publish(docWrapper: &mut DocumentWrapper, 
                        allowed_people: vector<address>, 
                        iter: address, keynoter: address, //necessarie per l'iter
                        ctx: &mut TxContext){ 
        //Zero Trust Policy
        let sender = tx_context::sender(ctx);
        assert!(manage_documents::bundle::is_allowed(docWrapper, &sender), EAccessNotAllowed);        

        
        convert::signal_doc_to_coordinator(iter,
                                        docWrapper.get_doc().alias(),
                                        docWrapper.get_doc().hash(),
                                        docWrapper.get_doc().itemIRI(),
                                        allowed_people,
                                        keynoter);
    }

    // === Tests ===
    #[test]
    fun test_create_document() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;

        //definisci clock
        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));
        //create identity
        let first_allowed = intelligible_identity::intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
            );
        //create empty vecmap
        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k= vector<String>[b"FRBRcountry".to_string(), 
                                                    b"typeOfDoc".to_string(), 
                                                    b"FRBRdate".to_string(), 
                                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                                    b"bill".to_string(), 
                                                    b"2025-07-11".to_string(),
                                                    b"123".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        //create allowed people vector
        let vec_people = vector<address>[first_allowed.to_address()];
        //create and share document
        manage_documents::manage_documents::create_document(
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
            test_scenario::ctx(scenario)
            );

       
        //test to request access
        test_scenario::next_tx(
            scenario, 
           first_allowed.to_address());
        {
            //estraggo il wrapper
            let wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            assert!(wrapper.get_doc().hash() == b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
                    EWrongDocImplementation);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        //drop dello scenario
        test_scenario::end(scenario_val);  
        clock.destroy_for_testing();
    }

    #[test]
    fun test_document_access() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;

        //definisci clock
        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));
        //create identity
        let first_allowed = intelligible_identity::intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
            );
        //create empty vecmap
        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k= vector<String>[b"FRBRcountry".to_string(), 
                                                    b"typeOfDoc".to_string(), 
                                                    b"FRBRdate".to_string(),
                                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                                    b"bill".to_string(), 
                                                    b"2025-07-11".to_string(),
                                                    b"123".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        //create allowed people vector
        let vec_people = vector<address>[first_allowed.to_address()];
        //create and share document
        manage_documents::manage_documents::create_document(
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
            test_scenario::ctx(scenario)
            );
       
        //test to request access
        test_scenario::next_tx(
            scenario, 
           first_allowed.to_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_access_doc(
                &mut wrapper, 
                test_scenario::ctx(scenario));
            //print(&b"Richiesta di accedere al doc con first_allowed".to_string());
            //print(&result);
            assert!(result, EAccessNotAllowed);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        //drop dello scenario
        test_scenario::end(scenario_val);  
        clock.destroy_for_testing();
    }


    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_document_access_fail() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let eve : address = @0xE6E;

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //create clock
        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));
        //create identity
        let first_allowed = intelligible_identity::intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
            );
        //create empty vecmap
        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k= vector<String>[b"FRBRcountry".to_string(), 
                                                    b"typeOfDoc".to_string(), 
                                                    b"FRBRdate".to_string(),
                                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                                    b"bill".to_string(), 
                                                    b"2025-07-11".to_string(),
                                                    b"123".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        //create allowed people vector
        let vec_people = vector<address>[first_allowed.to_address()];
        //create and share document
        manage_documents::manage_documents::create_document(
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
            test_scenario::ctx(scenario),

            );

        

        //test to request access
        test_scenario::next_tx(scenario, eve);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_access_doc(&mut wrapper, test_scenario::ctx(scenario));
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);

            if(result == false){
                abort EAccessNotAllowed
            }
        };

        //drop dello scenario
        test_scenario::end(scenario_val);
        clock.destroy_for_testing();

    }


    #[test]
    fun test_get_document() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        
        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        
        //define fake clock
        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));

        //create identity
        let first_allowed = intelligible_identity::intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
            );
        //create empty vecmap
        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k= vector<String>[b"FRBRcountry".to_string(), 
                                                    b"typeOfDoc".to_string(), 
                                                    b"FRBRdate".to_string(),
                                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                                    b"bill".to_string(), 
                                                    b"2025-07-11".to_string(),
                                                    b"123".to_string()];
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        //create allowed people vector
        let vec_people = vector<address>[first_allowed.to_address()];
        //create and share document
        manage_documents::manage_documents::create_document(
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
            test_scenario::ctx(scenario),
            );
        //test to request access
        test_scenario::next_tx(
            scenario, 
           first_allowed.to_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(
                &mut wrapper, 
                test_scenario::ctx(scenario));
            //print(&b"Richiesta di ottenere al doc con first_allowed".to_string());
            //print(&result);
            assert!(result.visible_alias() == b"C.123".to_string(), EWrongDocImplementation);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };

        //test to see the new doc
        test_scenario::next_epoch(
            scenario, 
           first_allowed.to_address());
        test_scenario::next_tx(scenario, first_allowed.to_address());
        {
            //estraggo il wrapper
            let mut wrapper2 = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(
                &mut wrapper2, 
                test_scenario::ctx(scenario));
            assert!(result.visible_alias()==b"C.123".to_string(), EWrongDocImplementation);
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper2);
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);   
        clock.destroy_for_testing();
    }
    

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_get_document_fail() { 
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let first_allowed  : address = @0xA71C3;
        let other : address = @0xB0B;
        let eve : address = @0xE6E;

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;

        //define fake clock
        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));

        //create identity
        let first_allowed = intelligible_identity::intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
            );
        //create empty vecmap
        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRdate".to_string()];
        let work_v = vector<String>[b"it".to_string(), b"bill".to_string(), b"2025-07-11".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        //create allowed people vector
        let vec_people = vector<address>[first_allowed.to_address()];
        //create and share document
        manage_documents::manage_documents::create_document(
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
            test_scenario::ctx(scenario),
            );
            
        //test to request access
        test_scenario::next_tx(scenario, eve);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(&mut wrapper, test_scenario::ctx(scenario));
            //print(&b"Richiesta di ottenere al doc con Eve".to_string()); //it doesnt print anything because it aborts
            //print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);
        clock.destroy_for_testing();

    }
}

