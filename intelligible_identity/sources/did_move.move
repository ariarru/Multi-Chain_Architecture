/// L'idea è creare un corrispettivo del DID Document addsress
/// controllare qui che sia corretto ed eventualmente 
/// produrne una sorta di interfaccia da utilizzare nei documenti
#[allow(unused_use, unused_field)]
module intelligible_identity::did_move{

    use std::string::{String};
    use iota::hex; //un carattere hex = 4 bit
    use utils::utils;
    use std::debug::print;
    use std::option;

    const EWrongAddressNotDID : u64 = 28;
    const EWrongTag : u64 = 29;
    const EWrongNetwork : u64 = 30;

    // indirizzo base did document:
    // did:iota:[network]:0x[64 caratteri esadecimali]
    // did:iota:main:0xe4edef97da1257e83cbeb49159cfdd2da6ac971ac447f233f8439cf29376ebfe

    public struct DIDaddress has drop{
        iota_did: String,       //iota-did = "did:iota:" iota-specific-idstring
        iota_network: Option<u8>,       //iota-network = 8lowercase-hex
        iota_tag: u32,          //iota-tag = "0x" 64lowercase-hex
        metadata: String,
    }

    public struct DIDDocument has store, drop{ // defined following: https://docs.iota.org/references/iota-identity/iota-did-method-spec#anatomy-of-the-encoded-did-document
        document_type: vector<u8>, //ByteArray[3]
        version: u8,
        encoding: u8,
        payload: Payload, //in realtà questo contiene: doc [contiene id (come did:0:0), verification method e authentication] e meta[contiene created updated]
    }

    public struct Payload has store, drop{
        doc: String,
        meta: String,
    }

    //=== Constructor ====
    public fun new_from_address(did_address : String) : DIDaddress{
        let parts = check_and_get(did_address);
        let instance : DIDaddress;
        if(parts.length() > 2) {
            instance = DIDaddress {
                        iota_did: parts[0],
                        iota_network: option::some<u8>(utils::sum_bytes_u8(parts[1].bytes())),
                        iota_tag : utils::sum_bytes_u32(parts[2].bytes()),
                        metadata: b"".to_string(),
                    };
        } else {
            instance = DIDaddress {
                        iota_did: parts[0],
                        iota_network: option::none<u8>(),
                        iota_tag :utils::sum_bytes_u32(parts[2].bytes()),
                        metadata: b"".to_string(),
                    };
        };

        instance 
    }

    public fun new_address_empty() : DIDaddress{
        DIDaddress {
            iota_did: b"did:iota".to_string(),
            iota_network: option::none<u8>(),
            iota_tag: 0,
            metadata: b"".to_string(),
        }
    }


    public fun new_doc() : DIDDocument{
        DIDDocument {
            document_type: b"DID",
            version: 1,
            encoding: 0,
            payload : Payload { 
                doc: b"did:0:0".to_string(), 
                meta:  b"ts-created; ts-updated".to_string()},
        }
    }

    //== Functions ==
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
        let mut returns = vector<String>[];
        let mut tokens = utils::split(
            address_to_check, 
            58      //ascii for ':'
            );
        print(&tokens);
        //assert is document type
        assert!(tokens[0] == b"did".to_string(), EWrongAddressNotDID);
        assert!(utils::check_lowercase(tokens[0]));
        //check for method name
        assert!(tokens[1] == b"iota".to_string(), EWrongAddressNotDID); 
        assert!(utils::check_lowercase(tokens[1]));

         //exctract first iota-did
        let mut did = tokens.remove(0);
        let iota = tokens.remove(0);
        did.append(b":".to_string());
        did.append(iota);
        did.append(b":".to_string());
        print(&did);
        print(&tokens);

        returns.push_back(did);

        //check and assert iota-specific-idstring
        if(tokens.length() >3){ 
            assert!(utils::check_lowercase(tokens[2]), EWrongNetwork);     //iota-network
            assert!(utils::check_lowercase(tokens[3]), EWrongTag);     //iota-tag -> identity address

            //check tag
            check_tag(tokens[3]);
            //TODO: per farlo corretto e completo, dovrei inserire un controllo sul fatto che sia l'address di un'identity

            returns.push_back(tokens[2]);
            returns.push_back(tokens[3]);
        } else {
            //means iota-specific-idstring has only tag
            assert!(utils::check_lowercase(tokens[2]), EWrongTag); 
            //check tag
            check_tag(tokens[2]);
            returns.push_back(tokens[2]);
        };

        returns
    }


    fun check_tag(full_tag : String){
        let tag = utils::split(
            full_tag,
            120                          //ascii value for 'x'
        );
    
        assert!(tag[0] == b"0".to_string(), EWrongTag);         //check first is a 0
        assert!(utils::check_is_hex(tag[1]), EWrongTag);   //check letters are between 0-9 and a-f
        assert!(tag[1].length() % 2 == 0, EWrongTag);           //check if is even chars
    }

    //== Getters ==
    public fun iota_did(did_address : &DIDaddress) : String{
        did_address.iota_did
    }
    
}