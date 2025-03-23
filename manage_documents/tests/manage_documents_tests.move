
#[test_only]
#[allow(unused_use, unused_variable)]
module manage_documents::manage_documents_tests {
    // uncomment this line to import the module
    use manage_documents::document::{Document};
    use manage_documents::identity::{AllowedList};
    use iota::test_scenario;
    use std::debug::{print};


    const ENotImplemented: u64 = 0;


    #[test]
    fun test_document_creation() {
        //utilizzo uno scenari per fare il mock del context

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let firstAllowed  : address = @0xA71C3;
        let other : address = @0xB0B;
        
        //caso super base
        let allowedList = manage_documents::identity::create_new_list(vector[@0xA71C3, @0xB0B]);

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //testo creazioned del documento
        test_scenario::next_tx(scenario, firstAllowed);
        {
            manage_documents::document::create_new_doc(test_scenario::ctx(scenario), @allowedList, b"C.0001".to_string(), b"Primo test di base".to_string(), b"Popolare".to_string(), b"{}{}{}".to_string());
        };
        //drop dello scenario
        test_scenario::end(scenario_val);
        
        
    }

    #[test]
    fun test_manage_documents() {
        abort ENotImplemented
    }

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents_tests::ENotImplemented)]
    fun test_manage_documents_fail() {
        abort ENotImplemented
    }
}
