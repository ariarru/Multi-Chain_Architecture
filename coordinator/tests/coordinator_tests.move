
#[test_only]
module coordinator::coordinator_tests{

    use intelligible_identity::institutional_entity::Institution;
    use iota::test_scenario;
    use std::string::{String};
    use std::debug::{print};
    use coordinator::iter::Iter;
    use coordinator::wrapper::LegislativeDocumentWrapper;

    const BasicSender : address = @0x5311370;

    //ref: https://www.senato.it/show-doc?leg=19&tipodoc=DDLPRES&id=1438999&idoggetto=0&part=ddlpres_ddlpres1&rif=0
    #[test]
    fun test_create_iter(){
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));

        //definizione persone autorizzate
        let people : vector<address> = vector[@0xb002, @0xc003];

        //definisco alias
        let alias = b"S.1295".to_string();
        //definizione akn_IRI 
        let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRsubtype".to_string(), b"FRBRauthor".to_string(), b"FRBRnumber".to_string(), b"FRBRname".to_string()];
        let work_v = vector<String>[b"ita".to_string(), b"Ddl".to_string(), b"DDLPRES".to_string(), b"#senato".to_string(), b"1295".to_string(), b"disgno di legge".to_string()];
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        let work = akn_ontology::work::new_from_vecmap(&mut work_info, clock.timestamp_ms());
        let expression = akn_ontology::expression::new(b"ita".to_string(), false, false);
        let manifestation = akn_ontology::manifestation::new(b"akn".to_string());
        let akn_iri = akn_ontology::item::new(work, expression, manifestation);
        print(&akn_ontology::item::get_IRI(&akn_iri));
        //check corrispondenza work e alias -> dove e quando farlo?
        assert!(akn_ontology::work::check_with_alias(&alias, &work));
        //altre variabili
        let teseo = b"REATI INFORMATICI, BASI DI DATI, TUTELA DELLA RISERVATEZZA".to_string();  
        
        //definisco transazione per recuperare tutti gli oggetti condivisi
        test_scenario::next_tx(scenario, BasicSender);
        {
            //definizione institution
            intelligible_identity::institutional_entity::new(
                test_scenario::ctx(scenario), 
                b"Senato".to_string(), 
                vector<address>[@0xa001, @0xb002, @0xc003]);
        };

        test_scenario::next_tx(scenario, BasicSender);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);

            //devo capire gestione iter
            coordinator::coordinator::new_iter(
                test_scenario::ctx(scenario), 
                &clock, 
                option::none(), 
                option::none(), 
                people, 
                alias, 
                b"senatrice (STEFANI)".to_string(), 
                @0x0000112, 
                teseo, 
                object::id_address(&senato), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(),
                option::none(), 
                option::none());

            //return shared
            test_scenario::return_shared(senato);
        };
        
        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);

    }


    #[test]
    fun test_add_doc_to_iter(){
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));

        //definizione persone autorizzate
        let people : vector<address> = vector[@0xb002, @0xc003];

        //definisco alias
        let alias = b"S.1279".to_string();
        //definizione akn_IRI 
        let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRsubtype".to_string(), b"FRBRauthor".to_string(), b"FRBRnumber".to_string(), b"FRBRname".to_string()];
        let work_v = vector<String>[b"ita".to_string(), b"Ddl".to_string(), b"DDLMESS".to_string(), b"#senato".to_string(), b"1279".to_string(), b"messaggio".to_string()];

        let expr_k = vector<String>[b"FRBRlanguage".to_string(), b"FRBRdate".to_string(), b"FRBRversionNumber".to_string(),b"FRBRauthor".to_string(), b"is_original".to_string()];
        let expr_v = vector<String>[b"it".to_string(), b"2025-05-27".to_string(), b"main".to_string(), b"#senato".to_string(), b"true".to_string()];

        let man_k = vector<String>[ b"FRBRformat".to_string()];
        let man_v = vector<String>[ b"akn".to_string()];

        let akn_iri = akn_ontology::item::new_from_vecmaps(
                                        clock.timestamp_ms(), 
                                        &mut  iota::vec_map::from_keys_values(work_k, work_v), 
                                        &mut iota::vec_map::from_keys_values(expr_k, expr_v), 
                                        &mut iota::vec_map::from_keys_values(man_k, man_v));
        
        print(&akn_ontology::item::get_IRI(&akn_iri));
        //check corrispondenza work e alias -> dove e quando farlo?
        //assert!(akn_ontology::work::check_with_alias(&alias, &work));
        
        //altre variabili
        let teseo = b"STATUTI, REGIONI A STATUTO SPECIALE, FRIULI-VENEZIA GIULIA".to_string();  
        
        //definisco transazione per recuperare tutti gli oggetti condivisi
        test_scenario::next_tx(scenario, BasicSender);
        {
            //definizione institution
            intelligible_identity::institutional_entity::new(
                test_scenario::ctx(scenario), 
                b"Senato".to_string(), 
                vector<address>[@0xa001, @0xb002, @0xc003]);
        };

        //
        test_scenario::next_tx(scenario, BasicSender);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);

            //devo capire gestione iter
            coordinator::coordinator::new_iter(
                test_scenario::ctx(scenario), 
                &clock, 
                option::none(), 
                option::none(), 
                people, 
                alias, 
                b"regionale".to_string(), 
                @0x0000112, 
                teseo, 
                object::id_address(&senato), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(),
                option::none(), 
                option::none());

            //return shared
            test_scenario::return_shared(senato);
        };

        //==doc accettato dal senato e reinviato alla camera==
        //aggiorno il vecchio documento da parte di un utente autorizzato
         //
        test_scenario::next_tx(scenario, @0xb002);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);

            //recupero il documento
            let mut wrapper = test_scenario::take_shared<LegislativeDocumentWrapper>(scenario);
            
            //aggiorno status del wrapper
            let new_status_senate_doc = coordinator::legislative_document::status_from_string(b"approvato".to_string(), option::none(), option::none(), option::none());
            coordinator::wrapper::update_status(test_scenario::ctx(scenario), &mut wrapper, new_status_senate_doc);

            //return shared
            test_scenario::return_shared(wrapper);
            test_scenario::return_shared(senato);
        };
        //definisco transazione per creare la camera come istituzione
        test_scenario::next_tx(scenario, BasicSender);
        {
            //definizione institution
            intelligible_identity::institutional_entity::new(
                test_scenario::ctx(scenario), 
                b"Camera".to_string(), 
                vector<address>[@0xc009, @0xc008, @0xc007]);
        };

        //definisco nuove info documento
        test_scenario::next_tx(scenario, BasicSender);
        {
            //recupero istituzione
            let camera = test_scenario::take_shared<Institution>(scenario);
            //recuper iter
            let mut iter = test_scenario::take_shared<Iter>(scenario);
            //recupero genitore -> hard code
            let wrapper = test_scenario::take_shared<LegislativeDocumentWrapper>(scenario);

            //definizione persone autorizzate
            let people : vector<address> = vector[@0xc008, @0xc007];

            //definisco alias
            let alias_c = b"C.976".to_string();
            //definizione akn_IRI 
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRsubtype".to_string(), b"FRBRauthor".to_string(), b"FRBRnumber".to_string(), b"FRBRname".to_string()];
            let work_v = vector<String>[b"ita".to_string(), b"Ddl".to_string(), b"DDLPRES".to_string(), b"#camera".to_string(), b"976".to_string(), b"disgno di legge".to_string()];

            let expr_k = vector<String>[b"FRBRlanguage".to_string(), b"FRBRdate".to_string(), b"FRBRversionNumber".to_string(),b"FRBRauthor".to_string(), b"is_current_version".to_string()];
            let expr_v = vector<String>[b"it".to_string(), b"2025-11-05".to_string(), b"main".to_string(), b"#camera".to_string(), b"false".to_string()];

            let man_k = vector<String>[  b"FRBRformat".to_string()];
            let man_v = vector<String>[b"akn".to_string()];

            let akn_iri = akn_ontology::item::new_from_vecmaps(
                                            clock.timestamp_ms(), 
                                            &mut  iota::vec_map::from_keys_values(work_k, work_v), 
                                            &mut iota::vec_map::from_keys_values(expr_k, expr_v), 
                                            &mut iota::vec_map::from_keys_values(man_k, man_v));
            
            print(&akn_ontology::item::get_IRI(&akn_iri));

            //devo capire gestione iter
            coordinator::coordinator::insert_new_document_into_iter(
                test_scenario::ctx(scenario), 
                &clock, 
                &mut iter, 
                option::some(vector<address>[object::id_address(&wrapper)]), 
                option::none(), 
                people, 
                alias_c, 
                b"regionale".to_string(), 
                @0xc009, 
                teseo, 
                object::id_address(&camera), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(), 
                option::none(), 
                option::none());

            //return shared
            test_scenario::return_shared(camera);
            test_scenario::return_shared(iter);
            test_scenario::return_shared(wrapper);
        };

        //test for correct iter
        test_scenario::next_tx(scenario, BasicSender);
        {
            let iter = test_scenario::take_shared<Iter>(scenario);
            print(&iter.print_iter_as_string());
            test_scenario::return_shared(iter);

        };
        
        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

    #[test]
    fun test_expression_B(){
                //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));

        //definizione persone autorizzate
        let people : vector<address> = vector[@0xb002, @0xc003];

        //altre variabili
        let teseo = b"STATUTI, REGIONI A STATUTO SPECIALE, FRIULI-VENEZIA GIULIA".to_string();  
        
        //definisco transazione per recuperare tutti gli oggetti condivisi
        test_scenario::next_tx(scenario, BasicSender);
        {
            //definizione institution
            intelligible_identity::institutional_entity::new(
                test_scenario::ctx(scenario), 
                b"Senato".to_string(), 
                vector<address>[@0xa001, @0xb002, @0xc003]);
        };

        //
        test_scenario::next_tx(scenario, BasicSender);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);
            
            //definisco alias
            let alias = b"S.1279".to_string();
            //definizione akn_IRI 
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRsubtype".to_string(), b"FRBRauthor".to_string(), b"FRBRnumber".to_string(), b"FRBRname".to_string()];
            let work_v = vector<String>[b"ita".to_string(), b"Ddl".to_string(), b"DDLMESS".to_string(), b"#senato".to_string(), b"1279".to_string(), b"messaggio".to_string()];

            let expr_k = vector<String>[b"FRBRlanguage".to_string(), b"FRBRdate".to_string(), b"FRBRversionNumber".to_string(),b"FRBRauthor".to_string(), b"is_original".to_string()];
            let expr_v = vector<String>[b"it".to_string(), b"2025-05-27".to_string(), b"main".to_string(), b"#senato".to_string(), b"true".to_string()];

            let man_k = vector<String>[ b"FRBRformat".to_string()];
            let man_v = vector<String>[ b"akn".to_string()];

            let akn_iri = akn_ontology::item::new_from_vecmaps(
                                            clock.timestamp_ms(), 
                                            &mut  iota::vec_map::from_keys_values(work_k, work_v), 
                                            &mut iota::vec_map::from_keys_values(expr_k, expr_v), 
                                            &mut iota::vec_map::from_keys_values(man_k, man_v));
            
            print(&akn_ontology::item::get_IRI(&akn_iri));
            //check corrispondenza work e alias -> dove e quando farlo?
            //assert!(akn_ontology::work::check_with_alias(&alias, &work));
            

            //devo capire gestione iter
            coordinator::coordinator::new_iter(
                test_scenario::ctx(scenario), 
                &clock, 
                option::none(), 
                option::none(), 
                people, 
                alias, 
                b"regionale".to_string(), 
                @0x0000112, 
                teseo, 
                object::id_address(&senato), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(),
                option::none(), 
                option::none());

            //return shared
            test_scenario::return_shared(senato);
        };

        //==doc accettato dal senato e reinviato alla camera==
        //aggiorno il vecchio documento da parte di un utente autorizzato
        test_scenario::next_tx(scenario, @0xb002);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);

            //recupero il documento
            let mut wrapper = test_scenario::take_shared<LegislativeDocumentWrapper>(scenario);
            
            //aggiorno status del wrapper
            let new_status_senate_doc = coordinator::legislative_document::status_from_string(b"approvato".to_string(), option::none(), option::none(), option::none());
            coordinator::wrapper::update_status(test_scenario::ctx(scenario), &mut wrapper, new_status_senate_doc);

            //return shared
            test_scenario::return_shared(wrapper);
            test_scenario::return_shared(senato);
        };

        test_scenario::next_tx(scenario, BasicSender);
        {
            //recupero istituzione
            let senato = test_scenario::take_shared<Institution>(scenario);
            //recupero iter
            let mut iter = test_scenario::take_shared<Iter>(scenario);
            //recupero il documento
            let wrapper = test_scenario::take_shared<LegislativeDocumentWrapper>(scenario);
            
            //new alias
            let new_alias = b"S.1279-B".to_string();
            //definizione akn_IRI 
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRsubtype".to_string(), b"FRBRauthor".to_string(), b"FRBRname".to_string()];
            let work_v = vector<String>[b"ita".to_string(), b"Ddl".to_string(), b"DDLPRES".to_string(), b"#senato".to_string(), b"1279-B".to_string()];

            let expr_k = vector<String>[b"FRBRlanguage".to_string(), b"FRBRdate".to_string(),b"FRBRauthor".to_string(), b"is_original".to_string()];
            let expr_v = vector<String>[b"it".to_string(), b"2025-11-06".to_string(), b"#senato".to_string(), b"true".to_string()];

            let man_k = vector<String>[ b"FRBRformat".to_string()];
            let man_v = vector<String>[ b"akn".to_string()];

            let akn_iri = akn_ontology::item::new_from_vecmaps(
                                            clock.timestamp_ms(), 
                                            &mut  iota::vec_map::from_keys_values(work_k, work_v), 
                                            &mut iota::vec_map::from_keys_values(expr_k, expr_v), 
                                            &mut iota::vec_map::from_keys_values(man_k, man_v));
            
            print(&akn_ontology::item::get_IRI(&akn_iri));
       

            //devo capire gestione iter
            coordinator::coordinator::insert_new_document_into_iter(
                test_scenario::ctx(scenario), 
                &clock, 
                &mut iter, 
                option::some(vector<address>[object::id_address(&wrapper)]), 
                option::none(), 
                people, 
                new_alias, 
                b"regionale".to_string(), 
                @0xc009, 
                teseo, 
                object::id_address(&senato), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(), 
                option::none(), 
                option::none());


            //return shared
            test_scenario::return_shared(wrapper);
            test_scenario::return_shared(iter);
            test_scenario::return_shared(senato);
        };

        //test for correct iter
        test_scenario::next_tx(scenario, BasicSender);
        {
            let iter = test_scenario::take_shared<Iter>(scenario);
            print(&iter.print_iter_as_string());
            test_scenario::return_shared(iter);

        };

        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

}