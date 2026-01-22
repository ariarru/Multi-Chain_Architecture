//Mock institutions as entities to built a basic model for confidentiality
module intelligible_identity::institutional_entity{

    use std::string::String;

    public struct Institution has key, store {
        id: UID,
        former_name: String,
        people: vector<address>,
    }

    //=====Constructors=====
    public fun new(ctx: &mut TxContext, name : String, addresses: vector<address>){
        let obj: Institution = Institution{
            id : object::new(ctx),
            former_name : name,
            people: addresses,
        };
        transfer::share_object(obj)
    }

    //=====Getters=====


    //=====Setters=====
}