
#[test_only]
module coordinator::coordinator_tests{

    use coordinator::coordinator;
    use manage_documents::manage_documents;
    use intelligible_identity::institutional_entity::Institution;
    use iota::test_scenario;
    use iota::clock::Clock;

    const BasicSender : address = @0x5311370;

    #[test]
    ///ref: https://www.senato.it/show-doc?leg=19&tipodoc=DDLPRES&id=1438999&idoggetto=0&part=ddlpres_ddlpres1&rif=0
    fun test_base_coordinator() {
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));
        
        //mock insitution
        intelligible_identity::institutional_entity::new(
            test_scenario::ctx(scenario), 
            b"Senato".to_string(), 
            vector<address>[@0xa001, @0xb002, @0xc003]);
        let senato = test_scenario::take_shared<Institution>(scenario);

        //mock identity
        let identity = @0x88888;
        test_scenario::next_tx(scenario, identity);
        /*  {
          let people : vector<address> = vector[@0xb002, @0xc003];
            let documento  = b"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);
            let mut empty_vec_map = iota::vec_map::empty<String, String>();
            manage_documents::manage_documents::create_document(
                hash_doc, 
                people,
                b"S.1111".to_string(), 
                b"it".to_string(), 
                b"draft".to_string(), 
                &clock, 
                true, 
                &mut empty_vec_map,
                test_scenario::ctx(scenario));
        }*/


        //create new document
        
        test_scenario::return_shared(senato);
        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

   /* #[test, expected_failure(abort_code = ::coordinator::coordinator_tests::ENotImplemented)]
    fun test_coordinator_fail() {
        abort ENotImplemented
    }*/

}