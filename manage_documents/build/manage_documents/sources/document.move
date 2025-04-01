/* this module is the resource Document
    a document has an id, a body, a version? and the sign of the last people who edit it

    TODO: adjust to use case
*/
#[allow(unused_variable)]
module manage_documents::document{
    use std::string::{String};

    //risorsa unica, contiene testo e riferimenti ad akomantoso, utile per versionamento
    public struct Document has key, store{
        id:UID,
        version: u32,
        identifier: String, //deve essere S.xxx o C.xxx
        body: String,
        source: String,
        AKOMANTOSO_url: String,
        parent: Option<address>,
    }

    //constructor
    public fun create_new_doc(ctx: &mut TxContext, addressList: address, identificativo: String, corpo: String, fonte: String, urlAK: String, p: Option<address>) {      
        let new_doc : Document = Document {
            id: object::new(ctx),
            version: 0,
            identifier: identificativo, //forma "S.xxx" o "C.xxx"
            body: corpo,
            source: fonte,
            AKOMANTOSO_url: urlAK,
            parent: p,
        };
        transfer::public_transfer(new_doc, addressList);
 
    }

    public fun create_empty_doc(ctx: &mut TxContext) : Document{
        let instance : Document = Document {
            id: object::new(ctx),
            version: 0,
            identifier: b"C.xxx".to_string(),
            body: b"this is an empty doc".to_string(),
            source: b"Popolare".to_string(),
            AKOMANTOSO_url: b"{}{}{}".to_string(),
            parent: option::none<address>(), //empty address
        };
        return instance
    }

    //getter 
    public(package) fun version(doc: &Document): u32{
        doc.version
    }

    public(package) fun identificativo(doc: &Document) :String {
        doc.identifier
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