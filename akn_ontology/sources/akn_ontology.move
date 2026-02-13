
/// Module: akn_ontology
module akn_ontology::akn_ontology{

    use std::string::{String};

    //====Helpers===========
    public fun elaborate_str(opt_str : Option<String>, char_ascii: u8) : Option<String> {
        if(option::is_none(&opt_str)){
            option::none<String>()
        } else {
            let s = opt_str.borrow();
            let step = utils::myutils::remove_white_spaces(s);
            let final_s = utils::myutils::remove_char_from_str(&step, char_ascii);
            option::some(final_s)
        }        
    }

}


// For Move coding conventions, see
// https://docs.iota.org/developer/iota-101/move-overview/conventions


