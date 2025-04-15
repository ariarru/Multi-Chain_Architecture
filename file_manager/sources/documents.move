/// Diverse tipologie di documenti della blockchain privata
module file_manager::documents{

    use intelligible_identity::intelligible_identity::{Identity};
    use std::string::{String};

    // ========= Structs ========
    //For the private blockchain there are different types of documents
    //le XX sono per capire l'organo di riferimento
    public enum Contents has store{
        DocumentiLavoro {
            author : Identity, 
            body: String, 
            last_edit: u64}, //tipo word?
        
        BozzeDDL { 
            source : String,
            natura: String, //ordinaria
            classificazioneTESEO: vector<String>,
            }, // Iniziativa: XX, Natura, (data presenzatione, assegnazione)-se bozza no, classificazione TESEO, articoli?  Per ora metto solo info generali --> ref: https://www.senato.it/leg/18/BGT/Schede/Ddliter/55170.htm 
        
        RelazioniIntroduttive {
            dst : String, //Camera di XXX
            data_arrivo : u64,
            protocollo : String,
            signed_by : Identity,
        }, //Camera di XX (Deputati o Senatori), data di arrivo -> DATE TIME, protcollo :String?, signed by : Identity??
        
        ODG {
            dst : String, //Camera, Senato
            data : u64,
            presentato_da : Identity,
            //gruppo_parlamentare: String
        }, //atto XX (camera, senato), data, presentato da, gruppo? --> ref: https://aic.camera.it/aic/scheda.html?core=aic&numero=9/02150/028&ramo=CAMERA&leg=19 
        
        Emendamenti {
            ref_doc : String, //AKOMANTOSO url
            num_articolo: u32,
            proposto_da: Identity,
            data: u64,
            num_bollettino : u32,
        }, //ref documento, articolo, proposto da, data, num bollettino? --> ref: https://www.camera.it/CDD-SearchWeb/index3.jsp?trp=2&Legislatura=19&idAtto=1038-B&tseduta=commissione&sesame=referente&commissioni=06&rifn=1038&rifs=&rift=B&mainFirmatario=& 
        
        VerbaliRiserv {
            author: Identity,
            body: String,
            date: u64,
        } 
    }

    public struct Document has key, store{
        id: UID,
        type_doc: Contents,
    }


    //======Constructors ======
    public fun new(ctx: &mut TxContext, content: Contents){
        let instance = Document { 
            id: object::new(ctx), 
            type_doc: content,
        };
        //TODO: share in the private blockchain
        transfer::public_share_object(instance);

    }


    //====== Getters ======
   
}
