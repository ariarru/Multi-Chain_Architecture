/// L'idea è creare un corrispettivo del DID Document addsress
/// controllare qui che sia corretto ed eventualmente 
/// produrne una sorta di interfaccia da utilizzare nei documenti
#[allow(unused_use, unused_field)]
module intelligible_identity::did_move{

    use std::string::{String};
    use iota::hex; //un carattere hex = 4 bit
    use utils::utils;
    use std::debug::print;

    const EWrongAddressNotDID : u64 = 28;

    // indirizzo base did document:
    // did:iota:[network]:0x[64 caratteri esadecimali]
    // did:iota:main:0xe4edef97da1257e83cbeb49159cfdd2da6ac971ac447f233f8439cf29376ebfe

    public struct DIDaddress{
        iota_did: String,       //iota-did = "did:iota:" iota-specific-idstring
        iota_network: u8,       //iota-network = 8lowercase-hex
        iota_tag: u32,          //iota-tag = "0x" 64lowercase-hex
    }

    //=== Constructor ====
    public fun new(did_address : String){
        let _parts = check_and_get(did_address);
        
        

    }

    public fun check(address_to_check: String){
        let tokens = utils::split(
            address_to_check, 
            58      //ascii for ':'
            );
        assert!(tokens[0] == b"did".to_string(), EWrongAddressNotDID);
        assert!(tokens[1] == b"iota".to_string(), EWrongAddressNotDID);
        print(&tokens);
    }

    public fun check_and_get(address_to_check: String) : vector<String>{
        let mut tokens = utils::split(
            address_to_check, 
            58      //ascii for ':'
            );
        print(&tokens);
        //assert iota-did first part
        assert!(tokens[0] == b"did".to_string(), EWrongAddressNotDID);
        assert!(tokens[1] == b"iota".to_string(), EWrongAddressNotDID);
        //check and assert iota-specific-idstring
        if(tokens.length() >3){ 
            assert!(utils::check_lowercase(tokens[2]));     //iota-network
            assert!(utils::check_lowercase(tokens[3]));     //iota-tag
        };
        
        //exctract first iota-did
        let mut did = tokens.remove(0);
        let iota = tokens.remove(0);
        did.append(b":".to_string());
        did.append(iota);
        did.append(b":".to_string());
        print(&did);
        print(&tokens);
        tokens
    }


    /*
    iota-did = "did:iota:" iota-specific-idstring
    iota-specific-idstring = [ iota-network ":" ] iota-tag
    iota-network = 8lowercase-hex
    iota-tag = "0x" 64lowercase-hex
    lowercase-hex = digit / "a" / "b" / "c" / "d" / "e" / "f"

    ========

    
    */
    
}