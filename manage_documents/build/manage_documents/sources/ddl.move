/* this module is the resource Document
    a document has an id, a body, a version? and the sign of the last people who edit it

    TODO: adjust to use case
*/
#[allow(unused_variable)]
module manage_documents::ddl{
    use std::string::{String};
    use intelligible_identity::intelligible_identity::{Identity};
    use std::hash;

    // =========== Structs =============
    public struct Document has key, store{
        id:UID,
        version: u32,
        //insert field childern : u32 as counter??
        identifier: String, //deve essere S.xxx o C.xxx
        body: String,
        source: String,
        AKOMANTOSO_url: String,
        parent: Option<vector<u8>>,
    }

    //Ciò del documento che può essere restituito a chi lo vuol vedere
    public struct VisibleDoc has copy, drop{
       // address: address,           //indirizzo del doc
        identifier: String,         //identificativo del DDL
        parent: vector<u8>,      //riferimento al genitore
        body: String,               //corpo
        source: String,             //fonte, ovvero parte che l'ha proposto
        AKOMANTOSO_url: String,     //url riferimento
       // version: u32,             //versione del doc?

    }

    //For the private blockchain there are different types of documents
    //le XX sono per capire l'organo di riferimento
    public enum Contents {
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

    // === Constructors ===
    public(package) fun new_doc(ctx: &mut TxContext, identificativo: String, corpo: String, fonte: String, urlAK: String, p: Option<vector<u8>>) : Document {      
        return Document {
            id: object::new(ctx),
            version: 0,
            identifier: identificativo, //forma "S.xxx" o "C.xxx"
            body: corpo,
            source: fonte,
            AKOMANTOSO_url: urlAK,
            parent: p,
        }
    }

    public(package) fun new_empty_doc(ctx: &mut TxContext) : Document{
        let instance : Document = Document {
            id: object::new(ctx),
            version: 0,
            identifier: b"C.xxx".to_string(),
            body: b"this is an empty doc".to_string(),
            source: b"Popolare".to_string(),
            AKOMANTOSO_url: b"{}{}{}".to_string(),
            parent: option::none<vector<u8>>(), //empty address
        };
        return instance
    }

    /*
    il nuovo doc si basa sul doc vecchio 
        -> new_id = new id
        -> new_version = old.increaseVersion() -> problemi con il Tangle di iota eheh
        -> new_identificativo = old.identificativo ???
        -> new_body = get from input
        -> new_source = old.source
        -> new_url = get from input ?? AKOMANTOSO url possono essere usati per versionamento dei documenti, ma non so se vogliamo crearne uno nuovo
        -> new_parent = old.id -> in questo modo possono esistere più nuove versioni grazie al Tangle di IOTA
    */
    public(package) fun new_version(ctx: &mut TxContext, old: &Document, new_body: String, new_url: String) : Document{
        return Document {
            id: object::new(ctx),
            version: old.version +1,
            identifier: old.identifier,
            body: new_body,
            source: old.source,
            AKOMANTOSO_url: new_url,
            parent: option::some(hash::sha3_256(old.id.to_bytes()))
            //parent: option::some(object::uid_to_address(&old.id)),
        }
    }

    // === Getters  ===
    public(package) fun version(doc: &Document): u32{
        doc.version
    }

    public(package) fun identifier(doc: &Document): String {
        doc.identifier
    }

    public(package) fun body(doc: &Document): String{
        doc.body
    }

    public fun url(doc: &Document): String{
        doc.AKOMANTOSO_url
    }

    public(package) fun to_visible(doc: &Document): VisibleDoc{
        return VisibleDoc {
            //address : doc.id.to_address(),
            identifier : doc.identifier,
            parent: doc.parent.get_with_default(vector[]),
            body: doc.body,
            source: doc.source,
            AKOMANTOSO_url: doc.url(),
        }
    }

    //=== Setters ===
    public fun increaseVersion(doc: &mut Document) {
       doc.version = doc.version + 1;
    }


/*

    public enum Source has store{ //deve essere pubblica ma i suoi campi sono privati
        GOVERNO,
        PARLAMENTARE,
        POPOLARE
    }

    //risorsa unica, contiene testo e riferimenti ad akomantoso, utile per versionamento
    public struct Document has key, store{
        id:UID,
        version: u32,
        identificativo: String, //deve essere S.xxx o C.xxx
        body: String,
        source: Source, //o forse Enum (governo, parlamentare, popolare)
        AKOMANTOSO_url: String,
    }


    

    //constructor
    public fun create_new_doc(ctx: &mut TxContext, addressList: address){ 
        transfer::public_transfer(Document{
            id: object::new(ctx),
            version: 0,
            identificativo: b"C.000".to_string(),
            body: b"This is a first test".to_string(),
            source: b"Popolare".to_string(),
            AKOMANTOSO_url: b"to define".to_string(),
        }, addressList)
    }

    //getter 
    public(package) fun version(doc: &Document): u32{
        doc.version
    }

    public(package) fun identificativo(doc: &Document) :String {
        doc.identificativo
    }

    public(package) fun body(doc: &Document): String{
        doc.body
    }

    public fun url(doc: &Document): String{
        doc.AKOMANTOSO_url
    }

    //setter
    public fun increaseVersion(doc: &mut Document) {
       doc.version = doc.version + 1;
    }
    
    //This function should be called only when there is a passage between one of the two chambers
    public fun composeIds(doc: &mut Document, new_id: String) {
        let divisor :String = std::string::utf8(b"-");
        divisor.append(new_id);
        doc.identificativo.append(divisor);
    }

    public fun is_owner(doc: &Document, person: &address){
       manage_documents::identity::is_in(doc.owner, person)
    }

    //save doc
    public fun save_doc(doc: &mut Document){
        //update auth?

    }

    */

}