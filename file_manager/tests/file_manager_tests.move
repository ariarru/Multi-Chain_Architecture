
#[test_only]
module file_manager::file_manager_tests{
    // uncomment this line to import the module
    use file_manager::file_manager;
    use iota::clock;

    const ENotImplemented: u64 = 0;

    #[test]
    fun test_file_manager() {
        let mut ctx = tx_context::dummy();
        let mut clock = clock::create_for_testing(&mut ctx);
        clock.increment_for_testing(42);
        assert!(clock.timestamp_ms() == 42);
        clock.destroy_for_testing();

    }

    #[test, expected_failure(abort_code = ::file_manager::file_manager_tests::ENotImplemented)]
    fun test_file_manager_fail() {
        abort ENotImplemented
    }
}
