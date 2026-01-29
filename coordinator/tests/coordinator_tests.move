
#[test_only]
module coordinator::coordinator_tests{

    use intelligible_identity::institutional_entity::Institution;
    use iota::test_scenario;
    use std::string::{String};
    use std::debug::{print};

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
        //TODO: make a better function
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
        let ateco = b"REATI INFORMATICI, BASI DI DATI, TUTELA DELLA RISERVATEZZA".to_string();  
        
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
                ateco, 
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
    fun test_add_doc(){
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
        //TODO: make a better function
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
        let ateco = b"REATI INFORMATICI, BASI DI DATI, TUTELA DELLA RISERVATEZZA".to_string();  
        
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
                ateco, 
                object::id_address(&senato), 
                akn_iri, 
                b"in corso".to_string(), 
                option::none(),
                option::none(), 
                option::none());

            //return shared
            test_scenario::return_shared(senato);
        };

        //TODO: complete
        
        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

}