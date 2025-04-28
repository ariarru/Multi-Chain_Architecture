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


    public fun check(address_to_check: String){
        let tokens = utils::split(
            address_to_check, 
            58      //ascii for ':'
            );
        assert!(tokens[0] == b"did".to_string(), EWrongAddressNotDID);
        assert!(tokens[1] == b"iota".to_string(), EWrongAddressNotDID);
        print(&tokens);
    }

    
}