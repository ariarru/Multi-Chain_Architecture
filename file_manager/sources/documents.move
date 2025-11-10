/// Diverse tipologie di documenti della blockchain privata
/// TODO: fix the control on IOTA Identities
module file_manager::documents{

    //use intelligible_identity::intelligible_identity::{Identity};
    use std::string::{String};

    // ========= Structs ========
    //For the private blockchain there are different types of documents
    //le XX sono per capire l'organo di riferimento
    public enum Contents has store{
        // 10
        DocumentiLavoro {
            author : address,//Identity, 
            body: String, 
            last_edit: u64}, //tipo word?
        //11
        BozzeDDL { 
            source : String,
            natura: String, //ordinaria
            classificazioneTESEO: vector<String>,
            }, // Iniziativa: XX, Natura, (data presenzatione, assegnazione)-se bozza no, classificazione TESEO, articoli?  Per ora metto solo info generali --> ref: https://www.senato.it/leg/18/BGT/Schede/Ddliter/55170.htm 
        //12
        RelazioneIntroduttiva {
            dst : String, //Camera di XXX
            data_arrivo : u64,
            protocollo : String,
            signed_by : address, //Identity,
        }, //Camera di XX (Deputati o Senatori), data di arrivo -> DATE TIME, protcollo :String?, signed by : Identity??
        //13
        ODG {
            dst : String, //Camera, Senato
            data : u64,
            presentato_da : address, //Identity,
            //gruppo_parlamentare: String
        }, //atto XX (camera, senato), data, presentato da, gruppo? --> ref: https://aic.camera.it/aic/scheda.html?core=aic&numero=9/02150/028&ramo=CAMERA&leg=19 
        //14
        Emendamento {
            ref_doc : String, //AKOMANTOSO url
            num_articolo: u32,
            proposto_da: address, //Identity,
            data: u64,
            num_bollettino : u32,
        }, //ref documento, articolo, proposto da, data, num bollettino? --> ref: https://www.camera.it/CDD-SearchWeb/index3.jsp?trp=2&Legislatura=19&idAtto=1038-B&tseduta=commissione&sesame=referente&commissioni=06&rifn=1038&rifs=&rift=B&mainFirmatario=& 
        //15
        VerbaleRiserv {
            author: address, //Identity,
            body: String,
            date: u64,
        } 
    }

    public struct Document has key, store{
        id: UID,
        doc_type: Contents,
        previous: Option<address>,  //parent fa riferimento all'address della sua versione precedente
    }


    //======Constructors ======
    public(package) fun new(ctx: &mut TxContext, content: Contents){
        let instance = Document { 
            id: object::new(ctx), 
            doc_type: content,
            previous: option::none(),
        };
        //TODO: share in the private blockchain
        transfer::public_share_object(instance);
    }

    public(package) fun new_version(ctx: &mut TxContext, content: Contents, old: &Document){
        let old_address = old.id.to_address();
        let instance = Document { 
            id: object::new(ctx), 
            doc_type: content,
            previous: option::some(old_address),
        };
        //TODO: share in the private blockchain
        transfer::public_share_object(instance);
    }

    public fun new_doc_lav(author: address, body: String, last_edit: u64) : Contents{
        Contents::DocumentiLavoro {
            author: author,
            body: body,
            last_edit: last_edit,
        }
    }

    //TODO: capire se inserire nell'iter la possibilità di far diventare questa un documento vero e proprio
    public fun new_bozza_ddl(source: String, natura: String, classificazioneTESEO: vector<String>) : Contents{
        Contents::BozzeDDL {
            source: source,
            natura: natura,
            classificazioneTESEO: classificazioneTESEO,
        }
    }

    public fun new_relazione(dst: String, data_arrivo: u64, protocollo: String, signed_by: address) : Contents{   
        Contents::RelazioneIntroduttiva {
            dst: dst,
            data_arrivo: data_arrivo,
            protocollo: protocollo,
            signed_by: signed_by,
        }
    }
    
    public fun new_doc_odg(dst: String, data: u64, presentato_da: address) : Contents{
        Contents::ODG {
            dst: dst,
            data: data,
            presentato_da: presentato_da,
        }
    }

    public fun new_doc_emendamenti(ref_doc: String, num_articolo: u32, proposto_da: address, data: u64, num_bollettino: u32) : Contents{
        Contents::Emendamento {
            ref_doc: ref_doc,
            num_articolo: num_articolo,
            proposto_da: proposto_da,
            data: data,
            num_bollettino: num_bollettino,
        }
    }

    public fun new_doc_verbali_riserv(author: address, body: String, date: u64) : Contents{
        Contents::VerbaleRiserv {
            author: author,
            body: body,
            date: date,
        }
    }   



    /*
    public(package) fun new_content(ctx: &mut TxContext, content_type : u32): Contents {
        //credo che questo debba essere implementato prima in modo da chiamare il giusto costruttore
        match(content_type){
            10 => Contents::DocumentiLavoro{},
            11 => ,
            12 => ,
            13 => ,
            14 => ,
            15 => ,
            _ => ,

        }
    }
    */
        
    



    //====== Getters ======
    public(package) fun get_contents(doc: &Document) : &Contents{
        &doc.doc_type
    }
}
