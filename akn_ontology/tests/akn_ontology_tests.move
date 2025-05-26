
#[test_only]
#[allow(unused_use)]
module akn_ontology::akn_ontology_tests{

    use akn_ontology::work;
    //use iota::clock;
    //use iota::test_scenario;
    use std::debug::{print};
    use akn_ontology::expression;
    use akn_ontology::manifestation;
    use akn_ontology::item;

    //const ENotImplemented: u64 = 0;
    const EWrongIRI : u64 = 1;

    // === Work Tests ===
    #[test]
    fun test_work_create_basic() {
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

        //print(&work.get_IRI());
        assert!(work.get_IRI() == b"/akn/it/act/2025-05-20".to_string(), EWrongIRI)

        /*
        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);*/
    }

    #[test]
    fun test_work_create_complex() {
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

        //print(&work.get_IRI());
        assert!(work.get_IRI() == b"/akn/ke/act/2025-05-20".to_string(), EWrongIRI);

        work::set_author(
            b"MinistryForeignAffairs".to_string(), 
            &mut work);
        work::set_distinctive_number(
            3, 
            &mut work);

        assert!(work.author() == b"MinistryForeignAffairs".to_string());
        assert!(work.number() == b"3".to_string());

        work::set_subtype(b"decree".to_string(), &mut work);
        //print(&work.get_IRI());
        assert!(work.get_IRI() == b"/akn/ke/act/decree/MinistryForeignAffairs/2025-05-20/3".to_string(), EWrongIRI);

        /*
        clock.destroy_for_testing();
        //drop dello scenario
        test_scenario::end(scenario_val);*/
    }

     #[test]
    fun test_work_create_full() {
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

        //print(&work.get_IRI());
        assert!(work.get_IRI() == b"/akn/UN/doc/standard/FAO/1981/2".to_string(), EWrongIRI);

        work::set_distinctive_name(b"CODEXSTAN33-1981".to_string(), &mut work);

        //print(&work.get_IRI());
        assert!(work.get_IRI() == b"/akn/UN/doc/standard/FAO/1981/CODEXSTAN33-1981".to_string());

    }

    //=== Expressions Test ===
    #[test]
    fun test_expression_create_basic() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let expression = expression::new(false);
        let iri = expression::get_IRI(&expression, &work);
        //print(&expression::get_IRI(&expression, &work));
        assert!(iri == b"/akn/sl/act/2004-02-13/2/@".to_string(), EWrongIRI);

    }

    #[test]
    fun test_expression_create() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new(false);
        expression::set_content_specific_date(
            1090404000000, 
            &mut expression);
        let iri = &expression::get_IRI(&expression, &work);
        //print(iri);
        assert!(iri == b"/akn/sl/act/2004-02-13/2/@2004-07-21".to_string(), EWrongIRI);
    }

    #[test]
    fun test_expression_create_complex() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new(false);
        expression::set_content_specific_date(
            1090404000000, 
            &mut expression);
        let dates = vector[1260615600000, 1262343600000];

        expression::set_identifiers(
            vector[utils::date_time::ms_to_string(dates[0]), 
                                    utils::date_time::ms_to_string(dates[1])], 
            &mut expression);
        let first_iri = &expression::get_IRI(&expression, &work);
        //print(first_iri);
        assert!(first_iri == b"/akn/sl/act/2004-02-13/2/@/2009-12-12;2010-01-01/2004-07-21".to_string(), EWrongIRI);

        work::set_distinctive_number(
            5, 
            &mut work);
        let second_iri = &expression::get_IRI(&expression, &work);
        //print(second_iri);
        assert!(second_iri == b"/akn/sl/act/2004-02-13/5/@/2009-12-12;2010-01-01/2004-07-21".to_string(), EWrongIRI)

    }

    #[test]
    fun test_expression_create_virtual() {
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);

        work::set_distinctive_number(
            2, 
            &mut work);
        
        let iri= &work::get_IRI(&work);
        //print(iri);
        assert!(iri == b"/akn/sl/act/2004-02-13/2".to_string(), EWrongIRI);

        let mut expression = expression::new_virtual();
        expression::set_content_specific_date(
            1167649200000, 
            &mut expression);
        expression::set_language(
            b"eng".to_string(), 
            &mut expression);

        let first_iri = &expression::get_IRI(&expression, &work);
        //print(first_iri);
        assert!(first_iri == b"/akn/sl/act/2004-02-13/2/eng:2007-01-01".to_string(), EWrongIRI);

        let mut work2 = work::new(
            b"ch".to_string(), 
            b"act".to_string(), 
            1241863200000);

        work::set_distinctive_number(
            432, 
            &mut work2);
        let changed_number = &work::get_IRI(&work2);
        //print(changed_number);
        assert!(changed_number == b"/akn/ch/act/2009-05-09/432".to_string(), EWrongIRI);

        let mut expression2 = expression::new_virtual();
        expression::set_language(
            b"deu".to_string(), 
            &mut expression2);

        let changed_expr = &expression::get_IRI(&expression2, &work2);
        //print(changed_expr);
        assert!(changed_expr == b"/akn/ch/act/2009-05-09/432/deu:".to_string(), EWrongIRI);


    }


    //===Manifestation-Item Tests===
    #[test]
    fun test_item_manifestation(){
        let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);
        akn_ontology::work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new(true);
        akn_ontology::expression::set_language(
            b"eng".to_string(), 
            &mut expression);
        let manifestation = manifestation::new(
            b"pdf".to_string());

        let itemIRI = item::new(
            work, 
            expression, 
            manifestation);
        let iri = akn_ontology::item::get_IRI(&itemIRI);
        //print(&iri);
        assert!(iri == b"/akn/sl/act/2004-02-13/2/eng.pdf".to_string(), EWrongIRI);
    }

    #[test]
    fun test_item_complex_manifestation(){
      let mut work = work::new(
            b"sl".to_string(), 
            b"act".to_string(), 
            1076670000000);
        akn_ontology::work::set_distinctive_number(
            2, 
            &mut work);

        let mut expression = expression::new(true);
        akn_ontology::expression::set_language(
            b"eng".to_string(), 
            &mut expression);
        akn_ontology::expression::set_content_specific_date(
                1090404000000,
                &mut expression
        );

        let mut manifestation = manifestation::new(
            b"akn".to_string());
        akn_ontology::manifestation::set_authoring_info(
            b"CIRSFID".to_string(), 
            &mut manifestation);
        akn_ontology::manifestation::set_date(
            1310724000000, 
            &mut manifestation);
        
        let itemIRI = item::new(
            work, 
            expression, 
            manifestation);
        let iri = akn_ontology::item::get_IRI(&itemIRI);
        //print(&iri);
        assert!(iri == b"/akn/sl/act/2004-02-13/2/eng@2004-07-21/CIRSFID/2011-07-15.akn".to_string(), EWrongIRI);
    }

    /*
    #[test, expected_failure(abort_code = ::akn_ontology::akn_ontology_tests::ENotImplemented)]
    fun test_akn_ontology_fail() {
        abort ENotImplemented
    }
    */
}

