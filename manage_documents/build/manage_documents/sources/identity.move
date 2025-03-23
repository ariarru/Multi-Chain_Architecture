
#[allow(unused_field)]
module manage_documents::identity{

    use manage_documents::document::{Document};
    //use std::string::{Self, String};


    public struct Bundle has key, store{
        id: UID,
        doc: Document,
        accessList: AllowedList,
    }

    public struct AllowedList has store, drop { //drop ability probabilmente da rimuovere
        people : vector<address>,
    }

    //basic constructor 
    public(package) fun create_new_list(ppl: vector<address>) : AllowedList {
        let instance = AllowedList{people: ppl};
        return instance
    }

    //get
    public fun people(list: &AllowedList): vector<address>{
        list.people
    }

    public fun getList(bundle: &mut Bundle): vector<address>{
        bundle.accessList.people
    }

    //check if person is within the allowed people list
    public fun is_allowed(bundle: &mut Bundle, person: &address){
        assert!(getList(bundle).contains(person))
        //TODO: vedi se serve un return
    }

    public fun is_in(list: &AllowedList, person: &address) : bool {
        list.people.contains(person)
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
    public struct AllowedList has store{
        people : vector<address>, //questo dipende TUTTO da come viene creato AllowedList, da dove viene creato e modificato
        group: Group, // ?? [o forse enum con Deputati, CommissioniCamera, AssembleaCamera, Senatori, CommissioniSenato, AssembleaSenato]
    }

    public(package) fun create_new_allowed_list(ppl: vector<address>, from: String): AllowedList{

        let instance= AllowedList { people: ppl, doc: document};
        return instance
    }


    //get
    public fun people(list: &AllowedList): vector<address>{
        list.people
    }

    //check if person is within the allowed people list
    public fun is_in(list: &AllowedList, person: &address){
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