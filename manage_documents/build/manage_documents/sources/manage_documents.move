
/// Module: manage_documents
#[allow(unused_use, unused_variable, unused_const)]
module manage_documents::manage_documents {

    use std::string::{String};
    use manage_documents::document::{Document};
    use manage_documents::identity::{DocumentWrapper}; 

    const EAccessNotAllowed: u64 = 401;

    //init
    // Non ho bisogno del one time witness perchè ogni volta che viene pubblicato il package creo un nuovo documento ?
    fun init(ctx: &mut TxContext){
        let doc = manage_documents::document::create_empty_doc(ctx);
        //creo doc vuoto con indirizzi decisi da me
        manage_documents::identity::create_bundle(
        ctx,
        doc, 
        vector[@0xA71C3, @0xB0B]);
        
    }

    //think about capability pattern

    //check access to the doc
    public fun request_access_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): bool{
        //check that the sender is allowed
        let sender = tx_context::sender(ctx);

        //CASO BASE con bundle
        //controllo che il sender sia parte di una lista che ho detto io     
        if(manage_documents::identity::is_allowed(docWrapper, &sender)){
            return true
        };
        return false 
    }

    //request access to document body
    public fun request_doc_body(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): String {
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::identity::is_allowed(docWrapper, &sender), EAccessNotAllowed);
        
        //se tutto ok chiedo il body
        manage_documents::identity::get_doc_body(docWrapper)    
    }

    //request to obtain the document
    public fun request_doc(docWrapper: &mut DocumentWrapper, ctx: &mut TxContext): &Document {
        let sender = tx_context::sender(ctx);
        //Zero Trust Policy
        assert!(manage_documents::identity::is_allowed(docWrapper, &sender), EAccessNotAllowed);
        
        //se tutto ok chiedo il body
        manage_documents::identity::get_doc(docWrapper)    
    }


    //to save check if the sender is in the allowed list of the document
    public fun save_edits(parent_doc: &mut Document, ctx: &mut TxContext, ){
        //prendo colui che vuole invocare il metodo
        let author = tx_context::sender(ctx);

        //CASO SUPER BASE
        //controllo che il sender sia parte di una lista che creo qui e ora     
        
        //controllo che sia autorizzato
        //Zero Trust Policy
        //assert!(manage_documents::identity::is_in(&allowedList, &author));

        //se tutto ok allora ?     
        //accetto le modifiche??
        //che succ??, da dove prendo le modifiche? child_doc??? mi faccio passare due documenti?
        //dovrei creare nuovo doc con author quello nuovo?
        
    }




    // === Tests ===
    #[test]
    fun test_document_access() {
        //utilizzo uno scenari per fare il mock del context
        use iota::test_scenario;
        use std::debug::{print};

        //definisco indirizzi per simulare utenti
        let admin  : address= @0xA151;
        let firstAllowed  : address = @0xA71C3;
        let other : address = @0xB0B;
        
        //caso super base

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario));
        };
        
        
        //test to request access
        test_scenario::next_tx(scenario, firstAllowed);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_access_doc(&mut wrapper, test_scenario::ctx(scenario));
            print(&b"Richiesta di accedere al doc con firstAllowed".to_string());
            print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        
        //test to access body
        test_scenario::next_tx(scenario, firstAllowed);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc_body(&mut wrapper, test_scenario::ctx(scenario));
            print(&b"Richiesta di prendere il body del doc con firstAllowed".to_string());
            print(&result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };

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
        let firstAllowed  : address = @0xA71C3;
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
            let result = request_access_doc(&mut wrapper, test_scenario::ctx(scenario));
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);

            if(result == false){
                abort EAccessNotAllowed
            }
        };
        

        //test to access body
        test_scenario::next_tx(scenario, eve);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc_body(&mut wrapper, test_scenario::ctx(scenario));

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)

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
        let firstAllowed  : address = @0xA71C3;
        let other : address = @0xB0B;
        
        //caso super base

        //definisco lo scenario
        let mut scenario_val = test_scenario::begin(admin);
        let scenario = &mut scenario_val;
        //first transaction to emulate module initialization
        {
            init(test_scenario::ctx(scenario));
        };
        
        
        //test to request access
        test_scenario::next_tx(scenario, firstAllowed);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(&mut wrapper, test_scenario::ctx(scenario));
            print(&b"Richiesta di ottenere al doc con firstAllowed".to_string());
            print(result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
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
        let firstAllowed  : address = @0xA71C3;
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
            print(&b"Richiesta di ottenere al doc con Eve".to_string());
            print(result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)

            
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);
    }
}

