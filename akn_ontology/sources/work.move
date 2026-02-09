//abstract concept of the legal resource
module akn_ontology::work{

    use std::string::{String};
    use iota::vec_map::VecMap;

    //TODO: probably all the check referred to metadata are to be done off-chain

    public struct WorkIRI has copy, store, drop{
        country_name: String,
        type_doc : String,
        subtype : Option<String>,
        author: Option<String>,
        creation_date: u64,
        number: Option<u16>,
        name: Option<String>
    }

    // == Contrutor ==
    public fun new(country_name: String, type_of_doc: String, date: u64): WorkIRI{
        WorkIRI {
            country_name: country_name,
            type_doc: type_of_doc,
            subtype: option::none<String>(),
            author: option::none<String>(),
            creation_date: date,
            number:option::none<u16>(),
            name: option::none<String>()
        }
    }

    public fun new_from_vecmap(work_info: &mut VecMap<String, String>) : WorkIRI {
        //mandatory fields
        let (_, country_name) = work_info.remove(&b"FRBRcountry".to_string());
        let (_, type_doc) = work_info.remove(&b"typeOfDoc".to_string()); 
        let (_, now) =work_info.remove(&b"FRBRdate".to_string());

        //optional fields
        let mut subtype = option::none<String>();
        if(work_info.contains(&b"FRBRsubtype".to_string())) {
             subtype = iota::vec_map::try_get(work_info, &b"FRBRsubtype".to_string());
        };
        let mut author = option::none<String>();
        if(work_info.contains(&b"FRBRauthor".to_string())) {
            author = iota::vec_map::try_get(work_info, &b"FRBRauthor".to_string());        
        };
        //TODO: handle misdirections
        let mut number = option::none<u16>();
        let mut name = option::none<String>();
        if(work_info.contains(&b"FRBRnumber".to_string())){
            let number_str : Option<String> = iota::vec_map::try_get(work_info, &b"FRBRnumber".to_string());
            number = std::u64::try_as_u16(utils::myutils::string_to_u64(option::borrow(&number_str)).extract());
        } else {
            name = iota::vec_map::try_get(work_info, &b"FRBRname".to_string());
        };

        WorkIRI {
            country_name: country_name,
            type_doc: type_doc,
            subtype: subtype,
            author: elaborate_str(author),
            creation_date: utils::date_time::string_to_ms(now),
            number: number,
            name: name,
        }
    }

    // == Setters ==
    public fun set_subtype(sub: String, work: &mut WorkIRI){
        work.subtype = option::some(sub);
    }
   
   public fun set_author(author: String, work: &mut WorkIRI){
    work.author = option::some(author);
   }
   
    //mutually exclusive
    public fun set_distinctive_number(number: u16, work: &mut WorkIRI){
        if(work.name.is_some()){
            work.name = option::none<String>();
        };
        work.number = option::some(number);
    }
    public fun set_distinctive_name(name: String, work: &mut WorkIRI){
        if(work.number.is_some()){
            work.number = option::none<u16>();
        };
        work.name = option::some(name);
    }

    // == Getters ==
    public fun get_IRI(work: &WorkIRI) : String{
        let mut iri : String = b"/akn/".to_string();
        let separator : String = std::string::utf8(b"/");

        //required fields
        iri.append(work.country_name);
        iri.append(separator);
        iri.append(work.type_doc);
        //append if present
        if(work.subtype.is_some()){
            iri.append(separator);
            let as_vec = work.subtype.to_vec();
            iri.append(as_vec[0]);
        };

        if(work.author.is_some()){
            iri.append(separator);
            let as_vec = work.author.to_vec();
            iri.append(as_vec[0]);
        };

        //this one is required
        iri.append(separator);
        //need to check if ms or simple yyyy
        if(utils::myutils::count_digits(work.creation_date) > 4){
            let date_str = utils::date_time::ms_to_string(work.creation_date);
            iri.append(date_str);
        } else {
            iri.append(work.creation_date.to_string());
        };
        

        if(work.name.is_some()){
            iri.append(separator);
            let as_vec = work.name.to_vec();
            iri.append(as_vec[0]);
        } else if(work.number.is_some()){
            iri.append(separator);
            let as_vec = work.number.to_vec();
            iri.append(as_vec[0].to_string());
        };
        return iri
    }

    public(package) fun get_vecmap(work: &WorkIRI) : VecMap<String, String> {
        let mut keys = vector[b"FRBRcountry".to_string(), 
                                            b"typeOfDoc".to_string(), 
                                            b"FRBRdate".to_string()];
        let mut val : vector<String> = vector[work.country_name, 
                                            work.type_doc, 
                                            utils::date_time::ms_to_string(work.creation_date)];

        if(work.subtype.is_some()){
            keys.push_back(b"FRBRsubtype".to_string());
            val.push_back(*work.subtype.borrow());
        };
        if(work.author.is_some()){
            keys.push_back(b"FRBRauthor".to_string());
            val.push_back(*work.author.borrow());
        };
        if(work.number.is_some()){
            keys.push_back(b"FRBRnumber".to_string());
            val.push_back((*work.number.borrow()).to_string());
        };
        if(work.name.is_some()){
            keys.push_back(b"FRBRname".to_string());
            val.push_back(*work.name.borrow());
        };

        iota::vec_map::from_keys_values(keys, val)

    }
    //getters for test, TODO:probably to remove
    public(package) fun country_name(work: &WorkIRI): String{
        work.country_name
    } 

    public(package) fun type_doc(work: &WorkIRI): String{
        work.type_doc
    } 

    public(package) fun subtype(work: &WorkIRI): String{
        if(work.subtype.is_some()){
            let vec = work.subtype.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun author(work: &WorkIRI): String{
        if(work.author.is_some()){
            let vec = work.author.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun creation_date(work: &WorkIRI): String{
        work.creation_date.to_string()
    }

    public(package) fun number(work: &WorkIRI): String{
        if(work.number.is_some()){
            let vec = work.number.to_vec();
            return vec[0].to_string()
        };
        return b"".to_string()
    } 

    public(package) fun name(work: &WorkIRI): String{
        if(work.name.is_some()){
            let vec = work.name.to_vec();
            return vec[0]
        };
        return b"".to_string()
    }


    //====Helpers===========
    fun elaborate_str(opt_str : Option<String>) : Option<String> {
        if(option::is_none(&opt_str)){
            option::none<String>()
        } else {
            let s = opt_str.borrow();
            let step = utils::myutils::remove_white_spaces(s);
            let final_s = utils::myutils::remove_char_from_str(&step, 35); //decimal ascii for #
            option::some(final_s)
        }        
    }

    public fun check_with_alias(alias: &String, work: &WorkIRI): bool{
        //TODO: handle when there is name and not number
        if(option::is_some(&work.number)){
            //I need to remove the first letter from the alias
            //46 is decimal ascii for .
            let split = utils::myutils::split(*alias, 46); 
            let alias_num = std::u64::try_as_u16(utils::myutils::string_to_u64(&split[1]).extract());

            if(option::borrow(&alias_num) == option::borrow(&work.number)) return true else return false
        } else if(option::is_some(&work.name)){
            //means it has the -B value
            let split = utils::myutils::split(*alias, 45);
            if(utils::myutils::equals(&split[1], work.name.borrow())) return true else return false
        };
        //if empty return true
        return true
    }
}