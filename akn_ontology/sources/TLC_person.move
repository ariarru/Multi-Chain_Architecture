//Module to describe the Akoma Ntoso IRI 
module akn_ontology::TLC_person{

    use std::string::{String};

    public struct Person {
        citizenship: String,
        first_name:String,
        family_name: String, 
        date: u64,
        note: Option<String>
    }

    //==Constructor ==
    public fun new(state_code: String, name: String, surname: String, date: u64) : Person{
        Person {
            citizenship: state_code,
            first_name: name,
            family_name: surname,
            date: date,
            note: option::none<String>(),
        }
    }
    
    public fun new_full(state_code: String, name: String, surname: String, date: u64, note: String) : Person{
        Person {
            citizenship: state_code,
            first_name: name,
            family_name: surname,
            date: date,
            note: option::some<String>(note),
        }
    }

    // == Getters===
    public fun get_IRI(person: &Person) : String{
        let separator = b".".to_string();
        let mut iri = person.citizenship;
        iri.append(separator);
        iri.append(person.first_name);
        iri.append(separator);
        iri.append(person.family_name);
        iri.append(separator);
        iri.append(utils::date_time::ms_to_string(person.date));
        if(person.note.is_some()){
            iri.append(separator);
            let as_vect = person.note.to_vec();
            iri.append(as_vect[0]);
        };
        return iri
    }

    //== Setters ==
    public fun set_additional_note(additional_info: String, person: &mut Person){
        person.note = option::some(additional_info);
    }
}