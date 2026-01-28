//any version of the expression whose content 
// is specified and different from others
module akn_ontology::expression{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use iota::vec_map::{VecMap};

    const EWrongExpressionField : u64 = 402;


    //TODO: all the check referred to metadata are to be done off-chain

    public struct ExpressionIRI has copy, store, drop{
        human_lang_code: Option<String>,
        char: String,
        identifiers_list : vector<String>,    //questo contiene FRBRversionNumber e FRBRdate -> TODO:gestire
        content_spec_date: Option<u64>,          
        authoriality: Option<String>,
        is_current_version : bool,
      //  version_number: Option<u16>, //va dentro identifiers
    }

    // == Contrutor ==
    //basic expression iri
    public fun new(current_version : bool): ExpressionIRI{
        ExpressionIRI {
            human_lang_code : option::none<String>(),
            char: b"@".to_string(),
            identifiers_list : vector<String>[],
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version: current_version,
           // version_number: option::none(),
        }
    }

    public fun new_from_vecmap( expression_info: &mut VecMap<String, String>) : ExpressionIRI {
        let mut expr = ExpressionIRI {
            human_lang_code : option::none<String>(),
            char: b"@".to_string(),
            identifiers_list : vector<String>[],
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version: false,
        };

        set_from_dictionary(expression_info, &mut expr);

        return expr
    }

    public fun new_virtual(): ExpressionIRI{
        ExpressionIRI {
            human_lang_code : option::none<String>(),
            char: b":".to_string(),
            identifiers_list : vector<String>[],
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version : false,
           // version_number: option::none()
        }
    }

    // == Setters ==
    public fun set_language(language: String, expression: &mut ExpressionIRI){
        expression.human_lang_code = option::some(language);
    }
   
    public fun set_identifiers(identifiers_list: vector<String>, expression: &mut ExpressionIRI){
        expression.identifiers_list = identifiers_list;
    }
   
    public fun set_content_specific_date(date: u64, expression: &mut ExpressionIRI){
        expression.content_spec_date = option::some(date);
        if(expression.is_current_version) expression.is_current_version = false;
    }
    public fun set_authoriality(authoring_info: String, expression: &mut ExpressionIRI){
        expression.authoriality = option::some(authoring_info);
    }
    public fun set_is_current_version(is_current: bool, expression: &mut ExpressionIRI){
        expression.is_current_version = is_current;
    }

    /*public fun set_version_number(num: u16, expression: &mut ExpressionIRI){
        expression.version_number = option::some(num);
    }*/

    public fun set_from_dictionary(expression_properties: &mut VecMap<String, String>, expr: &mut ExpressionIRI) {
        let mut was_at_least_one = false;
        if(expression_properties.contains(&b"FRBRlanguage".to_string())){
            was_at_least_one = true;
            let (_key, lang) = expression_properties.remove(&b"FRBRlanguage".to_string());
            set_language(
                lang, 
                expr)
        };
        if(expression_properties.contains(&b"identifiers".to_string())){
            was_at_least_one = true;
            let (_key, ids) = expression_properties.remove(&b"identifiers".to_string());
            akn_ontology::expression::set_identifiers(
                vector[ids],
                expr);
        };
        if(expression_properties.contains(&b"FRBRdate".to_string())){
            was_at_least_one = true;
            let (_key, date) = expression_properties.remove(&b"FRBRdate".to_string());
            akn_ontology::expression::set_content_specific_date(
                utils::myutils::string_to_u64(&date).extract(),
                expr);
        };
        if(expression_properties.contains(&b"FRBRauthor".to_string())){
            was_at_least_one = true;
            let (_key, auth) = expression_properties.remove(&b"FRBRauthor".to_string());
            let clean_str = utils::myutils::remove_white_spaces(&auth);
            akn_ontology::expression::set_authoriality(
                clean_str,
                expr);
        };
        if(expression_properties.contains(&b"is_current_version".to_string())){
            was_at_least_one = true;
            let (_key, is_current) = expression_properties.remove(&b"is_current_version".to_string());
            akn_ontology::expression::set_is_current_version(
                utils::myutils::boolean_from_str(&is_current).extract(),
                expr);
        };

        assert!(was_at_least_one, EWrongExpressionField);
    
    }

    // == Getters ==
    public fun get_IRI(expression: &ExpressionIRI, work: &WorkIRI) : String{
        let mut iri : String = work.get_IRI();
        let separator : String = std::string::utf8(b"/");
        //required
        iri.append(separator);
        let mut is_something_before =false;

        //append if present
        if(expression.human_lang_code.is_some()){
            let as_vec = expression.human_lang_code.to_vec();
            iri.append(as_vec[0]);
            is_something_before = true;
        };

        //required fields
        if(!expression.is_current_version){
            iri.append(expression.char);
            is_something_before = false;
        };

        if(!expression.identifiers_list.is_empty()){
            iri.append(separator);
            let comma = b";".to_string();
            let mut i = 0;
            let as_vec = expression.identifiers_list;

            while ( i < expression.identifiers_list.length()){
                iri.append(as_vec[i]);  
                i = i+1;   
                if(i < expression.identifiers_list.length()) iri.append(comma);     
            };
            
            is_something_before = true;
        };
        
        if(expression.content_spec_date.is_some()){
            if(is_something_before) iri.append(separator);
            let as_vec = expression.content_spec_date.to_vec();
            let date_str = utils::date_time::ms_to_string(as_vec[0]);
            iri.append(date_str);
            is_something_before = true;
        };

        if(expression.authoriality.is_some()){
            if(is_something_before) iri.append(separator);
            let as_vec = expression.authoriality.to_vec();
            iri.append(as_vec[0]);
        };
        return iri
    }

    //getters for test, probably to remove
    public(package) fun human_lang_code(expression: &ExpressionIRI): String{
        if(expression.human_lang_code.is_some()){
            let vec = expression.human_lang_code.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun identifiers_list(expression: &ExpressionIRI): vector<String>{
        expression.identifiers_list
    } 

    public(package) fun content_spec_date(expression: &ExpressionIRI): String{
        if(expression.content_spec_date.is_some()){
            let vec = expression.content_spec_date.to_vec();
            return vec[0].to_string()
        };
        return b"".to_string()
    } 

    public(package) fun authoriality(expression: &ExpressionIRI): String{
        if(expression.authoriality.is_some()){
            let vec = expression.authoriality.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 


}