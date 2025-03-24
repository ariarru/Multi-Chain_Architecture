
#[test_only]
#[allow(unused_use, unused_variable)]
module manage_documents::manage_documents_tests {
    // uncomment this line to import the module
    use manage_documents::document::{Document};
    use manage_documents::identity::{AllowedPeople};
    use std::debug::{print};


    const ENotImplemented: u64 = 0;



    #[test, expected_failure(abort_code = ::manage_documents::manage_documents_tests::ENotImplemented)]
    fun test_manage_documents() {
        abort ENotImplemented
    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents_tests::ENotImplemented)]
    fun test_manage_documents_fail() {
        abort ENotImplemented
    }
}
