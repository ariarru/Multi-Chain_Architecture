
#[test_only]
module utils::utils_tests{
    // uncomment this line to import the module
    use utils::myutils;
    use std::debug::{print};

    const ENotImplemented: u64 = 0;

    #[test]
    fun test_utils() {
        let string = b"ciao".to_string();
        let str_w_dot = b"pippo:Pluto:e-Paperino".to_string();
        let results = myutils::split(
            string, 
            105 );
        print(&b"Primo risultato".to_string());
        print(&results);

        let second_results = myutils::split(
            str_w_dot, 
            58);
        print(&b"Secondo risultato".to_string());
        print(&second_results);
    }


    #[test, expected_failure(abort_code = ::utils::utils_tests::ENotImplemented)]
    fun test_utils_fail() {
        abort ENotImplemented
    }
}


