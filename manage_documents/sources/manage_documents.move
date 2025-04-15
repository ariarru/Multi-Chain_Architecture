
/// Module: manage_documents
#[allow(unused_use, unused_variable, unused_const)]
module manage_documents::manage_documents {

    use std::string::{String};
    use manage_documents::document::{VisibleDoc};
    use manage_documents::bundle::{DocumentWrapper}; 
    use intelligible_identity::intelligible_identity::{Identity};


    const EAccessNotAllowed: u64 = 401;

    //init -> eseguita ogni volta che pubblico un pacchetto
    // mi serve solo per fase di testing
    //TODO: sostituire con l'effettiva funzione
    fun init(ctx: &mut TxContext){
     
        let doc = manage_documents::document::new_empty_doc(ctx);
        //creo doc vuoto con indirizzi decisi da me
        manage_documents::bundle::new_bundle(
        ctx,
        doc, 
        vector[]);
    }

    //think about capability pattern

    // ==== Getters - Request access =========
    //check access to the doc
    public fun request_access_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): bool{
        //check that the sender is allowed
        let sender = tx_context::sender(ctx);

        //CASO BASE con bundle
        //controllo che il sender sia parte di una lista che ho detto io     
        if(manage_documents::bundle::is_allowed(docWrapper, &sender)){
            return true
        };
        return false 
    }

    //request to obtain the document
    //TODO: implement a sort of Doc to string per itornare solo alcune informazioni e non tutte
    public fun request_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): VisibleDoc {
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::bundle::is_allowed(docWrapper, &sender), EAccessNotAllowed);
        
        //se tutto ok chiedo il body
        manage_documents::bundle::get_visible(docWrapper)    
    }

    //====Functions to create new documents =====
    // Save the new version of the document, within the same iter
    /// new body and new url are owned completely by the function
    public fun save_new_version(parent_doc: &mut DocumentWrapper, ctx: &mut TxContext, new_body: String, new_url: String, people: vector<Identity>) { 
        //prendo colui che vuole invocare il metodo
        let sender = tx_context::sender(ctx);

        //Zero Trust Policy
        assert!(manage_documents::bundle::is_allowed(parent_doc, &sender), EAccessNotAllowed);
        //get ref old version
        let old_doc = parent_doc.get_doc();

        let new_doc = manage_documents::document::new_version(ctx, old_doc, new_body, new_url);    
        //se tutto ok allora creo nuovo wrapper
        manage_documents::bundle::new_bundle(
        ctx,
        new_doc, 
        people);
 
    }



    // === Tests ===
    #[test]
    fun test_document_access() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario));
        };
        
        let first_allowed  = intelligible_identity::intelligible_identity::new(test_scenario::ctx(scenario), b"First Allowed".to_string());


        //test to request access
        test_scenario::next_tx(scenario, first_allowed.get_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_access_doc(
                &mut wrapper, 
                test_scenario::ctx(scenario));
            print(&b"Richiesta di accedere al doc con first_allowed".to_string());
            print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        
        //simple hot potato
        assert!(first_allowed.institution() == b"First Allowed".to_string());
        // Transfer the object back to the sender
        transfer::public_transfer(first_allowed, admin);
        //drop dello scenario
        test_scenario::end(scenario_val);  
    }


    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_document_access_fail() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let eve : address = @0xE6E;
        
        //caso super base

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario));
        };
        

        //test to request access
        test_scenario::next_tx(scenario, eve);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_access_doc(&mut wrapper, test_scenario::ctx(scenario));
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);

            if(result == false){
                abort EAccessNotAllowed
            }
        };

        //drop dello scenario
        test_scenario::end(scenario_val);
        
    }


    #[test]
    fun test_get_document() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        
        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario), allowed_people:);
        };
        
        let first_allowed  : Identity = intelligible_identity::intelligible_identity::new(test_scenario::ctx(scenario), b"First Allowed".to_string());
        let first_address = first_allowed.get_address();
        //test to request access
        test_scenario::next_tx(scenario, first_allowed.get_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(
                &mut wrapper, 
                test_scenario::ctx(scenario));
            print(&b"Richiesta di ottenere al doc con first_allowed".to_string());
            print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };


        //test to save new doc
        test_scenario::next_tx(scenario, first_allowed.get_address());
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            save_new_version(
                &mut wrapper, 
                test_scenario::ctx(scenario), 
                b"this is my new body".to_string(), 
                b"{new}{date}{url}".to_string(), 
                vector[first_allowed]);
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);
        };

        //test to see the new doc
        test_scenario::next_epoch(scenario, first_address);
        test_scenario::next_tx(scenario, admin);
        {
            print(&b"Seconda richiesta all'oggetto".to_string());
            //estraggo il wrapper
            let mut wrapper2 = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(
                &mut wrapper2, 
                test_scenario::ctx(scenario));
            print(&result);
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper2);
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);   
    }
    

    #[test, expected_failure(abort_code = ::manage_documents::manage_documents::EAccessNotAllowed)]
    fun test_get_document_fail() { 
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let first_allowed  : address = @0xA71C3;
        let other : address = @0xB0B;
        let eve : address = @0xE6E;

        //caso super base

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario));
        };
        
        
        //test to request access
        test_scenario::next_tx(scenario, eve);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(&mut wrapper, test_scenario::ctx(scenario));
            print(&b"Richiesta di ottenere al doc con Eve".to_string()); //it doesnt print anything because it aborts
            print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);
    }
}

