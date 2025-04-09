
/// Module: manage_documents
#[allow(unused_use, unused_variable, unused_const)]
module manage_documents::manage_documents {

    use std::string::{String};
    use manage_documents::document::{Document};
    use manage_documents::identity::{DocumentWrapper}; 

    const EAccessNotAllowed: u64 = 401;

    //init -> eseguita ogni volta che pubblico un pacchetto
    // mi serve solo per fase di testing
    //TODO: sostituire con l'effettiva funzione
    fun init(ctx: &mut TxContext){
        let idAlice = manage_documents::identity::create_new_identity(ctx, b"Alice".to_string());
        let idBob = manage_documents::identity::create_new_identity(ctx, b"Bob".to_string());
        let doc = manage_documents::document::create_empty_doc(ctx);
        //creo doc vuoto con indirizzi decisi da me
        manage_documents::identity::create_bundle(
        ctx,
        doc, 
        vector[manage_documents::identity::get_identity_address(&idAlice), manage_documents::identity::get_identity_address(&idBob)]);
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


    // Save the new version of the document, within the same iter
    // Therefore the people allowed are the same
    /// new body e new url sono owned completely by the function
    public fun save_new_version(parent_doc: &mut DocumentWrapper, ctx: &mut TxContext, new_body: String, new_url: String) { 
        //prendo colui che vuole invocare il metodo
        let sender = tx_context::sender(ctx);

        //Zero Trust Policy
        assert!(manage_documents::identity::is_allowed(parent_doc, &sender), EAccessNotAllowed);
        //get ref old version
        let old_doc = parent_doc.get_doc();

        let new_doc = manage_documents::document::create_new_version(ctx, old_doc, new_body, new_url);    
        //se tutto ok allora creo nuovo wrapper
        manage_documents::identity::create_bundle(
        ctx,
        new_doc, 
        parent_doc.get_list());
 
    }

    /* Allora, per fare nuovo wrpper mi serve il nuovo doc,
    il nuovo doc si basa sul doc vecchio 
        -> new_id = new id
        -> new_version = old.increaseVersion() -> problemi con il Tangle di iota eheh
        -> new_identificativo = old.identificativo ???
        -> new_body = get from input
        -> new_source = old.source
        -> new_url = get from input ?? AKOMANTOSO url possono essere usati per versionamento dei documenti, ma non so se vogliamo crearne uno nuovo
        -> new_parent = old.id -> in questo modo possono esistere più nuove versioni grazie al Tangle di IOTA
    */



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

        //test to save new doc
        test_scenario::next_tx(scenario, firstAllowed);
        {
            //estraggo il wrapper
            let mut wrapper = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            save_new_version(&mut wrapper, test_scenario::ctx(scenario), b"this is my new body".to_string(), b"{new}{date}{url}".to_string());
            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper);
        };

        //test to see the new doc
        test_scenario::next_epoch(scenario, firstAllowed);
        test_scenario::next_tx(scenario, other);
        {
            print(&b"Seconda richiesta all'oggetto".to_string());
            //estraggo il wrapper
            let mut wrapper2 = test_scenario::take_shared<DocumentWrapper>(scenario);
            //richiedo di avere il doc
            let result = request_doc(&mut wrapper2, test_scenario::ctx(scenario));
            print(result);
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
            print(&b"Richiesta di ottenere al doc con Eve".to_string()); //it doesnt print anything because it aborts
            print(result);

            //return l'oggetto estratto alla object pool
            test_scenario::return_shared(wrapper)
        };
        
        //drop dello scenario
        test_scenario::end(scenario_val);
    }
}

