
#[test_only]
module akn_ontology::akn_ontology_tests{

    use akn_ontology::work;
    //use iota::clock;
    //use iota::test_scenario;
    use std::debug::{print};
    use akn_ontology::expression;

    //const ENotImplemented: u64 = 0;

    // === Work Tests ===
    #[test]
    fun test_create_basic_work() {
        /*let admin  : address= @0xA151;
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val; 
        let clock = clock::create_for_testing(test_scenario::ctx(scenario));
        let now = clock.timestamp_ms(); */
        let now = 1747757776332;
        let work = work::new(
            b"it".to_string(), 
            b"act".to_string(), 
            now);

        assert!(work.country_name() == b"it".to_string());
        assert!(work.type_doc() == b"act".to_string());
        assert!(work.creation_date() == now.to_string());

        print(&work.get_IRI());

        /*
        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);*/
    }

    #[test]
    fun test_create_complex_work() {
        /*
        let admin  : address= @0xA151;
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        
        let clock = clock::create_for_testing(test_scenario::ctx(scenario));

        let now = clock.timestamp_ms();
        */
        let now = 1747757776332;
        let mut work = work::new(
            b"ke".to_string(), 
            b"act".to_string(), 
            now);

        assert!(work.country_name() == b"ke".to_string());
        assert!(work.type_doc() == b"act".to_string());
        assert!(work.creation_date() == now.to_string());

        print(&work.get_IRI());

        work::set_author(
            b"MinistryForeignAffairs".to_string(), 
            &mut work);
        work::set_distinctive_number(
            3, 
            &mut work);

        assert!(work.author() == b"MinistryForeignAffairs".to_string());
        assert!(work.number() == b"3".to_string());

        work::set_subtype(b"decree".to_string(), &mut work);
        print(&work.get_IRI());
        /*
        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);*/
    }

     #[test]
    fun test_create_full_work() {
        let mut work = work::new(
            b"UN".to_string(), 
            b"doc".to_string(), 
            1981);

        assert!(work.country_name() == b"UN".to_string());
        assert!(work.type_doc() == b"doc".to_string());
        assert!(work.creation_date() == b"1981".to_string());
        
        work::set_subtype(
            b"standard".to_string(), 
            &mut work);
        work::set_author(
            b"FAO".to_string(),
            &mut work);
        work::set_distinctive_number(
            2, 
            &mut work);

        assert!(work.author() == b"FAO".to_string());
        assert!(work.number() == b"2".to_string());

        print(&work.get_IRI());

        work::set_distinctive_name(b"CODEXSTAN33-1981".to_string(), &mut work);

        print(&work.get_IRI());

    }

    //=== Expressions Test ===
    #[test]
    fun test_create_basic_expression() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let expression = expression::new();
        print(&expression::get_IRI(&expression, &work))
    }

    #[test]
    fun test_create_expression() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new();
        expression::set_content_specific_date(
            1090404000000, 
            &mut expression);
        print(&expression::get_IRI(&expression, &work))
    }

    #[test]
    fun test_create_complex_expression() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new();
        expression::set_content_specific_date(
            1090404000000, 
            &mut expression);
        let dates = vector[1260615600000, 1262343600000];

        expression::set_identifiers(
            vector[utils::date_time::ms_to_string(dates[0]), 
                                    utils::date_time::ms_to_string(dates[1])], 
            &mut expression);
        print(&expression::get_IRI(&expression, &work))
    }

    /*
    #[test, expected_failure(abort_code = ::akn_ontology::akn_ontology_tests::ENotImplemented)]
    fun test_akn_ontology_fail() {
        abort ENotImplemented
    }
    */
}

