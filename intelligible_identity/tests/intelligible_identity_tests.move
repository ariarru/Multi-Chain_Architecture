
#[test_only]
#[allow(unused_use)]
module intelligible_identity::intelligible_identity_tests{
    // uncomment this line to import the module
    use intelligible_identity::did_move;
    use std::string::{String};


    #[test]
    fun test_intelligible_identity() {
        intelligible_identity::did_move::check(
            b"did:iota:0x23748294y2940913".to_string());
    }

    #[test]
    fun test_intelligible_identity_new() {
        let _did = intelligible_identity::did_move::new_from_address(b"did:iota:696f7461636861696e6964:0x706970706f".to_string());
    }

    #[test, expected_failure(abort_code = ::intelligible_identity::did_move::EWrongNetwork)]
    fun test_intelligible_identity_wrong_net() {
        let _did = intelligible_identity::did_move::new_from_address(b"did:iota:iota chain id:0x23748294y2940913".to_string());
    }

    #[test, expected_failure(abort_code = ::intelligible_identity::did_move::EWrongAddressNotDID)]
    fun test_intelligible_identity_fail_not_iota() {
        intelligible_identity::did_move::check(
            b"did:pi:0x23748294:2940913".to_string());
    }

    #[test, expected_failure(abort_code = ::intelligible_identity::did_move::EWrongAddressNotDID)]
    fun test_intelligible_identity_fail_uppercase() {
        intelligible_identity::did_move::check(
            b"did:IOTA:0x23748294:2940913".to_string());
    }

    #[test, expected_failure(abort_code = ::intelligible_identity::did_move::EWrongAddressNotDID)]
    fun test_intelligible_identity_fail_other() {
        intelligible_identity::did_move::check(
            b"did:pi:0x23748294:2940913".to_string());
    }

    #[test]
    fun test_identity() {
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;

        //simulate users
        let admin  : address= @0xA151;

        //mock scenario and context
        let mut scenario = test_scenario::begin(admin);

        //test_scenario::next_tx(scenario, admin);
        {
            let scenario_ctx = test_scenario::ctx(&mut scenario);
            let clock = clock::create_for_testing(scenario_ctx);


            let did = intelligible_identity::intelligible_identity::new(
                b"did:iota:main:0x707265736964656e74656d6174746172656c6c617265707562626c696361".to_string(),
                &clock,
                scenario_ctx
            );

            clock.destroy_for_testing();

            print(&did);
        };

        //drop dello scenario
        test_scenario::end(scenario);  
        
    }

    #[test]
    #[allow(unused_assignment)]
    fun test_identity_hierarchy() {
        use iota::test_scenario;
        use std::debug::{print};
        use iota::clock;
        use iota_identity::controller::ControllerCap;

        //simulate users
        let admin  : address= @0xA151;

        let mut address_A = @0x01;

        //mock scenario and context
        let mut scenario = test_scenario::begin(admin);
        
        test_scenario::next_tx(&mut scenario, admin);
        {
            let scenario_ctx = test_scenario::ctx(&mut scenario);
            let clock = clock::create_for_testing(scenario_ctx);


            let did_A = intelligible_identity::intelligible_identity::new(
                b"did:iota:main:0x707265736964656e74656d6174746172656c6c617265707562626c696361".to_string(),
                &clock,
                scenario_ctx
            );
            print(&b"did_A".to_string());
            print(&did_A);
            address_A = did_A.to_address();

            

            clock.destroy_for_testing();

        };

        //defining did_A as controller of did_B
        test_scenario::next_tx(&mut scenario, address_A);
        {
            use iota_identity::identity::Identity;

            let scenario_ctx = test_scenario::ctx(&mut scenario);
            let clock = clock::create_for_testing(scenario_ctx);

            let did_B = intelligible_identity::intelligible_identity::new_controlled(
                b"did:iota:main:0x707265736964656e746564656c636f6e7369676c696f".to_string(),
                &clock,
                scenario_ctx
            );
            print(&b"did_B".to_string());
            print(&did_B);

            /*
            //asserting correctness
            let mut first_identity_cap = scenario.take_from_address<ControllerCap>(address_A);
            let (token, borrow) = first_identity_cap.borrow();

            let mut second_identity = scenario.take_from_address<Identity>(did_B.to_address());

            assert!(
                second_identity.did_doc().controllers().contains(&first_identity_cap.id().to_inner()), //CAN NOT ASSERT CORRECTNESS 
                0,
            ); 
            */
            clock.destroy_for_testing();
        };



        //drop dello scenario
        test_scenario::end(scenario);
        
    }


}
