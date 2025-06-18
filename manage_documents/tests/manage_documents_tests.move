
#[test_only]
#[allow(unused_use, unused_variable, unused_const, unused_function)]
module manage_documents::manage_documents_tests {
    use manage_documents::document::{Document};
    use std::debug::{print};
    use iota_identity::identity::{Identity};
    use iota::test_scenario;
    use iota::clock::Clock;
    use intelligible_identity::intelligible_identity;


    const ENotImplemented: u64 = 0;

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
/*
    #[test]
    fun test_manage_documents_new_document() {
        //define scenario
        let mut scenario = test_scenario::begin(BasicSender);
        let scenario_ctx = test_scenario::ctx(&mut scenario);
        //define fake clock
        let clock = iota::clock::create_for_testing(scenario_ctx);
        //define identities
        let (admin, first_role, second_role) = create_identites(&clock, scenario_ctx);
        //make first document that is accessable to first_role
        test_scenario::next_tx(&mut scenario, admin.to_address());
        {
            let people = vector[admin as Identity, first_role as Identity];
            let documento  = b"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";
            let hash_doc = std::hash::sha2_256(documento);
            manage_documents::manage_documents::create_document(
                scenario_ctx, 
                hash_doc, 
                people,
                b"S.1111".to_string(), 
                b"it".to_string(), 
                b"draft".to_string(), 
                &clock, 
                true, 
                expression_properties);
        };

        //attemp document access as first_role


        //delete everything
        clock.destroy_for_testing();

    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents_tests::ENotImplemented)]
    fun test_manage_documents_new_document_fail() {
        //define scenario
        //define fake clock
        //define identities
        let (admin, first_role, second_role) = create_identites();
        //attemp document as second_role
        //delete everything
        clock.destroy_for_testing();
    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents_tests::ENotImplemented)]
    fun test_manage_documents_fail() {
        abort ENotImplemented
    }
  */  
}
