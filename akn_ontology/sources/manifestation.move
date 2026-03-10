//data format used to store expressions
module akn_ontology::manifestation{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};
    use iota::vec_map::VecMap;
    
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

    public fun new_from_vecmap(manifest_info: &mut VecMap<String, String>) : ManifestationIRI {
        //create basic instance
        let mut instance = ManifestationIRI {
            authoring_info: option::none<String>(),
            manifestation_date: option::none<u64>(),
            annotation: option::none<String>(),
            dot: b".".to_string(),
            data_format: b"akn".to_string(),
        };

        //look for data inside the VecMap for info
        if(manifest_info.contains(&b"FRBRauthor".to_string())){
            let (_key, auth) = manifest_info.remove(&b"FRBRauthor".to_string());
            let mut clean_str = akn_ontology::akn_ontology::elaborate_str(option::some(auth), 35);
            set_authoring_info(clean_str.extract(), &mut instance);
        };
        if(manifest_info.contains(&b"FRBRdate".to_string())){
            let (_key, date) = manifest_info.remove(&b"FRBRdate".to_string());
            set_date(utils::date_time::string_to_ms(date), &mut instance);
        };
        if(manifest_info.contains(&b"annotation".to_string())){
            let (_key, notes) = manifest_info.remove(&b"annotation".to_string());
            set_annotation(notes, &mut instance);
        };
        if(manifest_info.contains(&b"FRBRformat".to_string())){
            let (_key, format) = manifest_info.remove(&b"FRBRformat".to_string());
            instance.data_format = format;
        };
        
        return instance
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

    public(package) fun get_vecmap(manifestation: &ManifestationIRI) : VecMap<String, String>{
        let mut keys : vector<String> = vector[b"FRBRformat".to_string()];
        let mut val : vector<String> = vector[manifestation.data_format];

        if(manifestation.authoring_info.is_some()){
            keys.push_back(b"FRBRauthor".to_string());
            val.push_back(manifestation.authoring_info.to_vec()[0]);
        };
        if(manifestation.manifestation_date.is_some()){
            keys.push_back(b"FRBRdate".to_string());
            val.push_back(utils::date_time::ms_to_string(manifestation.manifestation_date.to_vec()[0]));
        };
        if(manifestation.annotation.is_some()){
            keys.push_back(b"annotation".to_string());
            val.push_back(manifestation.annotation.to_vec()[0]);
        };

        iota::vec_map::from_keys_values(keys, val)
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