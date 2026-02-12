
#[test_only]
#[allow(unused_use, unused_variable, unused_const, unused_function)]
module manage_documents::manage_documents_tests {
    use manage_documents::document::{Document};
    use std::debug::{print};
    use iota_identity::identity::{Identity};
    use iota::test_scenario;
    use iota::clock::Clock;
    use intelligible_identity::intelligible_identity;
    use std::string::{String};
    use manage_documents::bundle::{DocumentWrapper};
    use iota::clock;


    const ENotImplemented: u64 = 0;
    const ENotAuthorized : u64 = 410;
    const EWrongImplementation : u64 = 405;

    const BasicSender : address = @0x7357;

    fun create_identites(clock: &Clock, ctx : &mut TxContext): (ID, ID, ID){
        //identità Mattarella admin
        let admin = intelligible_identity::new(
                b"did:iota:main:0x707265736964656e74656d6174746172656c6c617265707562626c696361".to_string(),
                clock,
                ctx
            );
        //identità presidente della camera
        let camera = intelligible_identity::new_controlled(
                b"did:iota:main:0x646964707265736964656e746564656c6c6163616d657261".to_string(),
                clock,
                ctx
            );
        //identità del senato
        let senato = intelligible_identity::new_controlled(
                    b"did:iota:main:0x6964656e746974e0707265736964656e746564656c73656e61746f".to_string(),
                    clock,
                    ctx
                );
        (admin, camera, senato)
    }

    #[test]
    fun test_manage_documents_new_document() {
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));
        //define identities
        let (admin, first_role, second_role) = create_identites(&clock, test_scenario::ctx(scenario));
        //make first document that is accessable to first_role
        test_scenario::next_tx(scenario, admin.to_address());
        {
            let people : vector<address> = vector[admin.to_address(), first_role.to_address()];
            let documento  = b"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);

            let mut empty_vec_map = iota::vec_map::empty<String, String>();
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRdate".to_string()];
            let work_v = vector<String>[b"it".to_string(), b"draft".to_string(), b"2025-07-11".to_string()];
            let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
            manage_documents::manage_documents::create_document(
                test_scenario::ctx(scenario),
                &clock, 
                hash_doc, 
                people,
                b"S.1111".to_string(), 
                &mut work_info,
                &mut empty_vec_map,
                );
        };

        //attemp document access as first_role
        test_scenario::next_tx(scenario, first_role.to_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            assert!(manage_documents::bundle::is_allowed(&mut wrapper, &admin.to_address()), ENotAuthorized);
            assert!(manage_documents::bundle::is_allowed(&mut wrapper, &first_role.to_address()), ENotAuthorized);
            let visDoc = manage_documents::manage_documents::request_doc(&mut wrapper, test_scenario::ctx(scenario));
            assert!(visDoc.visible_alias() == b"S.1111".to_string());
             //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);
        };

        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_manage_documents_new_document_fail() {
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;

        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));
        //define identities
        let (admin, first_role, second_role) = create_identites(&clock, test_scenario::ctx(scenario));
        //make first document that is accessable to first_role
        test_scenario::next_tx(scenario, admin.to_address());
        {
            let people : vector<address> = vector[admin.to_address(), first_role.to_address()];
            let documento  = b"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);
            let mut empty_vec_map = iota::vec_map::empty<String, String>();
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRdate".to_string()];
            let work_v = vector<String>[b"it".to_string(), b"draft".to_string(), b"2025-07-11".to_string()];
            let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
            manage_documents::manage_documents::create_document(
                test_scenario::ctx(scenario),
                &clock, 
                hash_doc, 
                people,
                b"S.1111".to_string(), 
                &mut work_info,
                &mut empty_vec_map,
                );
        };

        //attemp document access as second_role
        test_scenario::next_tx(scenario, second_role.to_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            assert!(manage_documents::bundle::is_allowed(&mut wrapper, &admin.to_address()), ENotAuthorized);
            assert!(manage_documents::bundle::is_allowed(&mut wrapper, &first_role.to_address()), ENotAuthorized);
            let visDoc = manage_documents::manage_documents::request_doc(&mut wrapper, test_scenario::ctx(scenario));
             //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);
        };

        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

     #[test]
    fun test_manage_documents_new_version() {
        //define scenario
        let mut scenario_val = test_scenario::begin(BasicSender);
        let scenario = &mut scenario_val;
        //define fake clock
        let clock = iota::clock::create_for_testing(test_scenario::ctx(scenario));
        //define identities
        let (admin, first_role, second_role) = create_identites(&clock, test_scenario::ctx(scenario));
        //make first document that is accessable to first_role
        test_scenario::next_tx(scenario, admin.to_address());
        {
            let people : vector<address> = vector[admin.to_address(), first_role.to_address()];
            let documento  = b"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);
            let mut empty_vec_map = iota::vec_map::empty<String, String>();
            let work_k= vector<String>[b"FRBRcountry".to_string(), b"typeOfDoc".to_string(), b"FRBRdate".to_string(), b"FRBRnumber".to_string()];
            let work_v = vector<String>[b"it".to_string(), b"draft".to_string(), b"2025-07-11".to_string(), b"1111".to_string()];
            let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
            manage_documents::manage_documents::create_document(
                test_scenario::ctx(scenario),
                &clock, 
                hash_doc, 
                people,
                b"S.1111".to_string(), 
                &mut work_info,
                &mut empty_vec_map,
                );
        };

        //save new version as admin
        test_scenario::next_tx(scenario, admin.to_address());
        {
            //estraggo il wrapper
            let mut old_wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            
            let people : vector<address> = vector[second_role.to_address()];
            let documento  = b"Lorem ipsum dolor sit quoque tu brute, fili mi, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);
            //let's test the expressions map
            let mut vec_map = iota::vec_map::empty<String, String>();
            vec_map.insert(b"FRBRauthor".to_string(), b"testing publisher".to_string());
            vec_map.insert(b"FRBRlanguage".to_string(), b"lat".to_string());
            manage_documents::manage_documents::save_new_version(
                &mut old_wrapper, 
                people, 
                hash_doc, 
                std::option::some(b"S.1112".to_string()), 
                b"it".to_string(), 
                b"bill".to_string(), 
                &clock, 
                &mut vec_map,
                test_scenario::ctx(scenario));
            
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(old_wrapper);
        };

        //check new version
        test_scenario::next_tx(scenario, second_role.to_address());
        {
            let documento  = b"Lorem ipsum dolor sit quoque tu brute, fili mi, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);

            //estraggo il wrapper
            let old_wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            let mut new_wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            assert!(manage_documents::bundle::is_allowed(&mut new_wrapper, &second_role.to_address()), ENotAuthorized);
            let visDoc = manage_documents::manage_documents::request_doc(&mut new_wrapper, test_scenario::ctx(scenario));
            assert!(visDoc.visible_alias() == b"S.1112".to_string(), EWrongImplementation);
            assert!(new_wrapper.get_doc().hash() == hash_doc, EWrongImplementation);
            //print(&new_wrapper.get_doc().aknIRI());
            let mut iri_str = b"/akn/it/bill/0/1112/lat@testingpublisher.".to_string();
            iri_str.append(std::string::utf8(b"dba72804cc9504a82bbaa13ed4a83a0e2c6219d7e45125cf57fd10cbab957a97"));
            assert!(new_wrapper.get_doc().aknIRI() == iri_str, EWrongImplementation);
            
            
            
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(new_wrapper);
            test_scenario::return_shared(old_wrapper);

        };

        //delete everything
        clock.destroy_for_testing();
        test_scenario::end(scenario_val);
    }

     #[test]
    fun test_publish_success() {
        use intelligible_identity::intelligible_identity;

        let admin = @0xA151;
        let iter_addr = @0x1234;
        let keynoter_addr = @0x5678;

        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;

        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));

        let first_allowed = intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
        );

        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k = vector<String>[b"FRBRcountry".to_string(), 
                                    b"typeOfDoc".to_string(), 
                                    b"FRBRdate".to_string(), 
                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                    b"bill".to_string(), 
                                    b"2025-07-11".to_string(),
                                    b"123".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        let vec_people = vector<address>[first_allowed.to_address()];

        manage_documents::manage_documents::create_document(
            test_scenario::ctx(scenario),
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
        );

        test_scenario::next_tx(scenario, first_allowed.to_address());
        {
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            
            let publish_allowed_people = vector<address>[admin, first_allowed.to_address()];
            
            manage_documents::manage_documents::publish(
                test_scenario::ctx(scenario),
                &mut wrapper,
                publish_allowed_people,
                iter_addr,
                keynoter_addr
            );

            test_scenario::return_shared(wrapper);
        };

        test_scenario::end(scenario_val);
        clock.destroy_for_testing();
    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_publish_unauthorized() {
        use intelligible_identity::intelligible_identity;
        let admin = @0xA151;
        let eve = @0xE6E;
        let iter_addr = @0x1234;
        let keynoter_addr = @0x5678;

        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;

        let clock = iota::clock::create_for_testing(
            test_scenario::ctx(scenario));

        let first_allowed = intelligible_identity::new(
            b"did:iota:0x74657374".to_string(),
            &clock,
            test_scenario::ctx(scenario), 
        );

        let mut empty_vec_map = iota::vec_map::empty<String, String>();
        let work_k = vector<String>[b"FRBRcountry".to_string(), 
                                    b"typeOfDoc".to_string(), 
                                    b"FRBRdate".to_string(), 
                                    b"FRBRnumber".to_string()];
        let work_v = vector<String>[b"it".to_string(), 
                                    b"bill".to_string(), 
                                    b"2025-07-11".to_string(),
                                    b"123".to_string()];
        
        let mut work_info = iota::vec_map::from_keys_values(work_k, work_v);
        let vec_people = vector<address>[first_allowed.to_address()];

        manage_documents::manage_documents::create_document(
            test_scenario::ctx(scenario),
            &clock, 
            b"b954cfb5c7902967b03b3a830201114a0f6005fe0e01009dfd4c765ef34df1cb", 
            vec_people, 
            b"C.123".to_string(), 
            &mut work_info,
            &mut empty_vec_map, 
        );

        test_scenario::next_tx(scenario, eve);
        {
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            
            let publish_allowed_people = vector<address>[admin, first_allowed.to_address()];
            
            manage_documents::manage_documents::publish(
                test_scenario::ctx(scenario),
                &mut wrapper,
                publish_allowed_people,
                iter_addr,
                keynoter_addr
            );

            test_scenario::return_shared(wrapper);
        };

        test_scenario::end(scenario_val);
        clock.destroy_for_testing();
    }

    
}
