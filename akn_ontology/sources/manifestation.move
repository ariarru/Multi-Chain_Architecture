//data format used to store expressions
module akn_ontology::manifestation{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};
    //TODO: all the check referred to metadata are to be done off-chain

    public struct ManifestationIRI has copy, store, drop{
        authoring_info: Option<String>,
        manifestation_date: Option<u64>,
        annotation : Option<String>,
        dot: String, 
        data_format: String
    }

    // == Contrutor ==
    //basic manifestation iri
    public fun new(format: String): ManifestationIRI{
        ManifestationIRI {
            authoring_info : option::none<String>(),
            manifestation_date : option::none<u64>(),
            annotation: option::none<String>(),
            dot: b".".to_string(),
            data_format: format
        }
    }

    // == Setters ==
    public fun set_authoring_info(info: String, manifestation: &mut ManifestationIRI){
        manifestation.authoring_info = option::some(info);
    }
    public fun set_date(date: u64, manifestation: &mut ManifestationIRI){
        manifestation.manifestation_date = option::some(date);
    }
    public fun set_annotation(annotation: String, manifestation: &mut ManifestationIRI){
        manifestation.annotation = option::some(annotation);
    }


    // == Getters ==
    public fun get_IRI(manifestation: &ManifestationIRI, expression: &ExpressionIRI, work: &WorkIRI) : String{
        let mut iri : String = akn_ontology::expression::get_IRI(expression, work);
        let separator : String = std::string::utf8(b"/");
        let mut is_something_before = false;

        //append if present
        if(manifestation.authoring_info.is_some()){
            iri.append(separator);
            let as_vec = manifestation.authoring_info.to_vec();
            iri.append(as_vec[0]);
            is_something_before = true;
        };
        if(manifestation.manifestation_date.is_some()){
            if(is_something_before) iri.append(separator);
            let as_vec = manifestation.manifestation_date.to_vec();
            let date_str = utils::date_time::ms_to_string(as_vec[0]);
            iri.append(date_str);
            is_something_before = true;
        };
        if(manifestation.annotation.is_some()){
            if(is_something_before) iri.append(separator);
            let as_vec = manifestation.annotation.to_vec();
            iri.append(as_vec[0]);
        };

        //required fields
        iri.append(manifestation.dot);
        iri.append(manifestation.data_format);
   
        return iri
    }

    //getters for test, probably to remove
    public(package) fun authoring_info(manifestation: &ManifestationIRI): String{
        if(manifestation.authoring_info.is_some()){
            let vec = manifestation.authoring_info.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun manifestation_date(manifestation: &ManifestationIRI): String{
        if(manifestation.manifestation_date.is_some()){
            let vec = manifestation.manifestation_date.to_vec();
            return vec[0].to_string()
        };
        return b"".to_string()
    } 

    public(package) fun annotation(manifestation: &ManifestationIRI): String{
        if(manifestation.annotation.is_some()){
            let vec = manifestation.annotation.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

}