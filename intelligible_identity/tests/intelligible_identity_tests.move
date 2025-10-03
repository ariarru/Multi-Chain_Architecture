
#[test_only]
#[allow(unused_use)]
module intelligible_identity::intelligible_identity_tests{
    use intelligible_identity::did_move;
    use std::string::{String};
    use iota::test_scenario;
    use iota::clock;
    use iota_identity::controller::ControllerCap;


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

}
