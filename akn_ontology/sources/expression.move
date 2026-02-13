//any version of the expression whose content 
// is specified and different from others
module akn_ontology::expression{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use iota::vec_map::{VecMap};

    const EWrongExpressionField : u64 = 402;


    //TODO: all the check referred to metadata are to be done off-chain

    public struct ExpressionIRI has copy, store, drop{
        human_lang_code: String,
        char: String,
        content_spec_date: Option<u64>,     
        authoriality: Option<String>,
        is_current_version : bool,
        is_original : bool,
        identifier_version_number: Option<String>, 
    }

    // == Contrutor ==
    //basic expression iri
    public fun new(lang: String, current_version : bool, is_original:bool): ExpressionIRI{
        ExpressionIRI {
            human_lang_code : lang,
            char: b"@".to_string(),
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version: current_version,
            identifier_version_number: option::none(),
            is_original: is_original,
        }
    }

    public fun new_from_vecmap( expression_info: &mut VecMap<String, String>) : ExpressionIRI {
        let mut expr = ExpressionIRI {
            human_lang_code : b"".to_string(),
            char: b"@".to_string(),
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version: false,
            identifier_version_number: option::none(),
            is_original : false,
        };

        set_from_dictionary(expression_info, &mut expr);

        return expr
    }

    public fun new_virtual(lang: String): ExpressionIRI{
        ExpressionIRI {
            human_lang_code : lang,
            char: b":".to_string(),
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
            is_current_version : false,
            identifier_version_number: option::none(),
            is_original: false
        }
    }

    // == Setters ==
    public fun set_language(language: String, expression: &mut ExpressionIRI){
        expression.human_lang_code = language;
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

    public fun set_version(val: String, expression: &mut ExpressionIRI){
        expression.identifier_version_number = option::some(val);
    }

    #[allow(unused_assignment)]
    public fun set_from_dictionary(expression_properties: &mut VecMap<String, String>, expr: &mut ExpressionIRI) {
        let mut was_at_least_one = false;
        if(expression_properties.contains(&b"FRBRlanguage".to_string())){
            was_at_least_one = true;
            let (_key, lang) = expression_properties.remove(&b"FRBRlanguage".to_string());
            set_language(
                lang, 
                expr)
        };
        
        if(expression_properties.contains(&b"FRBRdate".to_string())){
            was_at_least_one = true;
            let (_key, date) = expression_properties.remove(&b"FRBRdate".to_string());
            set_content_specific_date(
                utils::date_time::string_to_ms(date),
                expr);
        };
        if(expression_properties.contains(&b"FRBRversionNumber".to_string())){
            was_at_least_one = true;
            let (_key, val) = expression_properties.remove(&b"FRBRversionNumber".to_string());
            set_version(val,expr);
        };
        if(expression_properties.contains(&b"FRBRauthor".to_string())){
            was_at_least_one = true;
            let (_key, auth) = expression_properties.remove(&b"FRBRauthor".to_string());
            let mut clean_str = akn_ontology::akn_ontology::elaborate_str(option::some(auth), 35);
            set_authoriality(
                clean_str.extract(),
                expr);
        };

        if(expression_properties.contains(&b"is_current_version".to_string())){
            was_at_least_one = true;
            let (_key, is_current) = expression_properties.remove(&b"is_current_version".to_string());
            akn_ontology::expression::set_is_current_version(
                utils::myutils::str_to_bool(&is_current).extract(),
                expr);
        };

        if(expression_properties.contains(&b"is_original".to_string())){
            was_at_least_one = true;
            let (_key, is_current) = expression_properties.remove(&b"is_original".to_string());
            akn_ontology::expression::set_is_current_version(
                utils::myutils::str_to_bool(&is_current).extract(),
                expr);
        };

        //assert!(was_at_least_one, EWrongExpressionField); -> could be empty
    
    }

    // == Getters ==
    public fun get_IRI(expression: &ExpressionIRI, work: &WorkIRI) : String{
        let mut iri : String = work.get_IRI();
        let separator : String = std::string::utf8(b"/");
        //required
        iri.append(separator);
        //append lang
        iri.append(expression.human_lang_code);
        
        //append if present
        //need flags for the 
        let mut is_something_before =false;
        let mut had_at = false;
        //required fields
        if(!expression.is_current_version || expression.is_original){
            iri.append(expression.char);
            had_at = true;
            is_something_before = false;
        };

        //identifiers
        let mut is_there_identifiers = false;
        let comma = b";".to_string();

        if(expression.content_spec_date.is_some()){
            if(!had_at){
                iri.append(expression.char);
                had_at = true;
            } else if(is_something_before) iri.append(separator);
            let as_vec = expression.content_spec_date.to_vec();
            let date_str = utils::date_time::ms_to_string(as_vec[0]);
            iri.append(date_str);
            is_something_before = true;
            is_there_identifiers = true;
        };

        if(expression.identifier_version_number.is_some()){
            if(!had_at){
                iri.append(expression.char);
                had_at = true;
            } else if(is_something_before && !is_there_identifiers) iri.append(separator);
            if(is_there_identifiers) iri.append(comma);
            let as_vec = expression.identifier_version_number.to_vec();
            iri.append(as_vec[0]);
        };

        if(expression.authoriality.is_some()){
            if(!had_at)iri.append(expression.char)            
            else if(is_something_before) iri.append(separator);
            let as_vec = expression.authoriality.to_vec();
            iri.append(as_vec[0]);
        };
        return iri
    }

    public(package) fun get_vecmap(expr : &ExpressionIRI) : VecMap<String, String> {
        let mut keys = vector[b"FRBRlanguage".to_string(), 
                                        b"is_current_version".to_string(), 
                                        b"is_original".to_string()];
        let mut val : vector<String> = vector[expr.human_lang_code, 
                                            utils::myutils::bool_to_str(expr.is_current_version), 
                                            utils::myutils::bool_to_str(expr.is_original)];

        if(expr.content_spec_date.is_some()){
            keys.push_back(b"FRBRdate".to_string());
            val.push_back(utils::date_time::ms_to_string((*expr.content_spec_date.borrow())));
        };

        if(expr.authoriality.is_some()){
            keys.push_back(b"FRBRauthor".to_string());
            val.push_back(*expr.authoriality.borrow());
        };

        if(expr.identifier_version_number.is_some()){
            keys.push_back(b"FRBRversionNumber".to_string());
            val.push_back(expr.identifier_version_number.to_vec()[0]);
        };

        iota::vec_map::from_keys_values(keys, val)
    }

    //getters for test, probably to remove
    public(package) fun human_lang_code(expression: &ExpressionIRI): String{
        return expression.human_lang_code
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