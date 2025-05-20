//any version of the expression whose content 
// is specified and different from others
module akn_ontology::expression{

    use std::string::{String};
    use akn_ontology::work::{Work};

    //TODO: all the check referred to metadata are to be done off-chain

    public struct Expression has drop{
        human_lang_code: Option<String>,
        identifiers_list : vector<String>, //se qui c'è il tempo devo modificare un sacco di cose
        content_spec_date: Option<u64>, //forse da cambiare in String
        authoriality: Option<String>
    }

    // == Contrutor ==
    //basic expression iri
    public fun new(): Expression{
        Expression {
            human_lang_code : option::none<String>(),
            identifiers_list : vector<String>[],
            content_spec_date : option::none<u64>(),
            authoriality: option::none<String>(),
        }
    }

    // == Setters ==
    public fun set_language(language: String, expression: &mut Expression){
        expression.human_lang_code = option::some(language);
    }
   
   public fun set_identifiers(identifiers_list: vector<String>, expression: &mut Expression){
        expression.identifiers_list = identifiers_list;
    }
   
    public fun set_content_specific_date(date: u64, expression: &mut Expression){
        expression.content_spec_date = option::some(date);
    }
    public fun set_authoriality(authoring_info: String, expression: &mut Expression){
        expression.authoriality = option::some(authoring_info);
    }

    // == Getters ==
    public fun get_IRI(expression: &Expression, work: &Work) : String{
        let mut iri : String = work.get_IRI();
        let separator : String = std::string::utf8(b"/");
        iri.append(separator);

        //append if present
        if(expression.human_lang_code.is_some()){
            iri.append(separator);
            let as_vec = expression.human_lang_code.to_vec();
            iri.append(as_vec[0]);
        };

        //required fields
        iri.append(b"@".to_string());

        let mut is_something_before =false;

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
    public(package) fun human_lang_code(expression: &Expression): String{
        if(expression.human_lang_code.is_some()){
            let vec = expression.human_lang_code.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun identifiers_list(expression: &Expression): vector<String>{
        expression.identifiers_list
    } 

    public(package) fun content_spec_date(expression: &Expression): String{
        if(expression.content_spec_date.is_some()){
            let vec = expression.content_spec_date.to_vec();
            return vec[0].to_string()
        };
        return b"".to_string()
    } 

    public(package) fun authoriality(expression: &Expression): String{
        if(expression.authoriality.is_some()){
            let vec = expression.authoriality.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 


}