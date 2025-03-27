
///potrei usare il borrow-reference paradigm
///     use iota::borrow::{Referent, Borrow};
///ma, ho davvero necessità di riportare l'oggetto?
/// potrei permettere una copia del documento e ritornare quella -> ma è sicuro?

#[allow(lint(self_transfer), unused_use, unused_field)]
module manage_documents::identity{

    use manage_documents::document::{Document};
    use std::string::{String};

    ///NEW IDEA: creare un wrapper che contiene Document e Allowed List, 
    /// nel ledger esiste solo il wrapper e per accedere al documento bisogna passare per il blocco
    /// passando per il blocco osso anche gestire il check dell'allowed list -> risolvo problema per controllo accessi
    public struct DocumentWrapper has key, store{
        id: UID,
        doc: Document,
        accessList: vector<address>,
    }

    // Create a new instance of a DocumentWrapper, given the 
    // vector of the addresses allowed to interact with the document
    public fun create_bundle(ctx: &mut TxContext, document: Document, people: vector<address>) {
        //crea l'oggetto che li contiene
        let instance : DocumentWrapper = DocumentWrapper {
                    id: object::new(ctx),
                    doc: document,
                    accessList : people, 
        };    
        //'pubblica' l'oggetto
        transfer::share_object(instance)
    }


   
    // == Getters ==
    public(package) fun get_doc_body(bundle: &DocumentWrapper) : String{
        //inserire un altro controllo??
        bundle.doc.body()
    }

    public(package) fun get_doc(bundle: &DocumentWrapper) : Document {
       //POTREI trasferire la proprietà del document alla lista degli indirrizi (che non ha un indirizzo)
       bundle.doc
    }

    // == Functions ==
    //check if person is within the allowed people list
    public fun is_allowed(bundle: &mut DocumentWrapper, person: &address): bool{
        bundle.accessList.contains(person)
    }


/*

    public enum Group has store{
        Deputati,
        CommissioneCamera,
        AssembleaCamera,
        Senatori,
        CommissioniSenato,
        AssembleaSenato,
        EInvalidGroup {errorCode: u64}
    }
    public struct AllowedPeople has store{
        people : vector<address>, //questo dipende TUTTO da come viene creato AllowedPeople, da dove viene creato e modificato
        group: Group, // ?? [o forse enum con Deputati, CommissioniCamera, AssembleaCamera, Senatori, CommissioniSenato, AssembleaSenato]
    }

    public(package) fun create_new_allowed_list(ppl: vector<address>, from: String): AllowedPeople{

        let instance= AllowedPeople { people: ppl, doc: document};
        return instance
    }


    //get
    public fun people(list: &AllowedPeople): vector<address>{
        list.people
    }

    //check if person is within the allowed people list
    public fun is_in(list: &AllowedPeople, person: &address){
        assert!(list.people.contains(person))
    }

    //molto rudimentale
    fun switch_case(input: String): Optional<Group> {
        if (string::equals(input, string::utf8(b"Deputati"))) {
            return Group::Deputati
        } else if (string::equals(input, string::utf8(b"CommissioneCamera"))) {
            return Group::CommissioneCamera
        } else if (string::equals(input, string::utf8(b"AssembleaCamera"))) {
            return Group::AssembleaCamera
        } else if (string::equals(input, string::utf8(b"Senatori"))) {
            return Group::Senatori
        } else if (string::equals(input, string::utf8(b"CommissioniSenato"))) {
            return Group::CommissioniSenato
        } else if (input.equals(string::utf8(b"AssembleaSenato"))) {
            return Group::AssembleaSenato
        } else {
            return null
        }
    }

*/

}