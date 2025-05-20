
#[test_only]
module akn_ontology::akn_ontology_tests{
    // uncomment this line to import the module
    use akn_ontology::work;
    use iota::clock;
    use iota::test_scenario;
    use std::debug::{print};



    const ENotImplemented: u64 = 0;

    #[test]
    fun test_create_basic_work() {
        let admin  : address= @0xA151;
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        
        let clock = clock::create_for_testing(test_scenario::ctx(scenario));

        let now = clock.timestamp_ms();
        let work = work::new(
            b"it".to_string(), 
            b"act".to_string(), 
            now);

        assert!(work.country_name() == b"it".to_string());
        assert!(work.type_doc() == b"act".to_string());
        assert!(work.creation_date() == now.to_string());

        print(&work.get_IRI());

        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);
    }

    #[test]
    fun test_create_complex_work() {
        let admin  : address= @0xA151;
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        
        let clock = clock::create_for_testing(test_scenario::ctx(scenario));

        let now = clock.timestamp_ms();
        let mut work = work::new(
            b"ke".to_string(), 
            b"act".to_string(), 
            now);

        assert!(work.country_name() == b"ke".to_string());
        assert!(work.type_doc() == b"act".to_string());
        assert!(work.creation_date() == now.to_string());

        print(&work.get_IRI());

        work::set_author(b"MinistryForeignAffairs".to_string(), &mut work);
        work::set_distinctive_number(3, &mut work);

        assert!(work.author() == b"MinistryForeignAffairs".to_string());
        assert!(work.number() == b"3".to_string());

        work::set_subtype(b"decree".to_string(), &mut work);
        print(&work.get_IRI());

        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);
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
        
        work::set_subtype(b"standard".to_string(), &mut work);
        work::set_author(b"FAO".to_string(), &mut work);
        work::set_distinctive_number(2, &mut work);

        assert!(work.author() == b"FAO".to_string());
        assert!(work.number() == b"2".to_string());

        print(&work.get_IRI());

        work::set_distinctive_name(b"CODEXSTAN33-1981".to_string(), &mut work);

        print(&work.get_IRI());

    }

    #[test, expected_failure(abort_code = ::akn_ontology::akn_ontology_tests::ENotImplemented)]
    fun test_akn_ontology_fail() {
        abort ENotImplemented
    }


}

