
/// Module: utils
#[allow(unused_use)]
module utils::utils{

    use std::string::{String};
    use iota::hex; //un carattere hex = 4 bit
    use std::debug::{print};

    //implement a split function
    public fun split(str: String, token_separator_ascii: u8) : vector<String>{
        //prendi tutti i bytes
        let bytes: &vector<u8> = str.as_bytes();
        let mut results_token : vector<String> = vector[];
        let mut i = 0;
        let mut first = 0;
        let max = bytes.length();
        //let mess = b"Sono entrato nell'if".to_string();
        //cicla per tutti i bytes
        while(i < max) {
           // print(&bytes[i]);
           // print(&str.substring(first, i));
            //se sono == token_separator allora aggiugi a results, token con split
            if(bytes[i] == token_separator_ascii){
                results_token.push_back(str.substring(first, i));
                first = i + 1;
               // print(&mess);
            };
            i =  i + 1;
        };
        results_token.push_back(str.substring(first, max));
        return results_token
    }

    //check all characters are lowercase
    public fun check_lowercase(str: String) : bool{
        let mut judgment = true;
        //prendi tutti i bytes
        let bytes: &vector<u8> = str.as_bytes();
        //cicla per ogni byte
        let mut i = 0;
        let max = bytes.length();
        //controlla che sia tra 97 e 122 ascii
        while(i < max) {
            if(bytes[i] >= 97 && bytes[i]<=122 || bytes[i] >= 30 && bytes[i]<=39){} else {
                judgment = false;
            };
            i =  i + 1;
        };
        judgment
    }
  
}

// For Move coding conventions, see
// https://docs.iota.org/developer/iota-101/move-overview/conventions


