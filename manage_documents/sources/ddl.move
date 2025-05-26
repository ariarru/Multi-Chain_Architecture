/// Main Document struct and actions
#[allow(unused_variable)]
module manage_documents::ddl{
    use std::string::{String};
    use std::hash;
    use akn_ontology::item::{ItemIRI};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};

    // =========== Structs =============
    public struct Document has key, store{
        id:UID,
        version: u32,
        identifier: String, //deve essere S.xxx o C.xxx
        source: String,
        akn_id: ItemIRI,
        parent: Option<vector<u8>>,
    }

    //Ciò del documento che può essere restituito a chi lo vuol vedere
    public struct VisibleDoc has copy, drop{
       // address: address,         //indirizzo del doc
        identifier: String,         //identificativo del DDL
        parent: vector<u8>,         //riferimento al genitore
        source: String,             //fonte, ovvero parte che l'ha proposto
        akn_id: String,     //url riferimento
    }

    // === Constructors ===
    public(package) fun new_doc(ctx: &mut TxContext, 
                                identificativo: String, fonte: String, 
                                akn_work: WorkIRI, akn_expression: ExpressionIRI, 
                                p: Option<vector<u8>>) : Document {  

        //get new id                                
        let item_id = object::new(ctx);
        //put the new id as the format of the document
        let manifestation = akn_ontology::manifestation::new(item_id.to_address().to_string());
        let akn= akn_ontology::item::new(akn_work, akn_expression, manifestation);
        //create the new document
        Document {
            id: item_id,
            version: 0,
            identifier: identificativo, //forma "S.xxx" o "C.xxx"
            source: fonte,
            akn_id: akn,
            parent: p,
        }



    }

    public(package) fun new_empty_doc(ctx: &mut TxContext, item: ItemIRI) : Document{
        Document {
            id: object::new(ctx),
            version: 0,
            identifier: b"C.xxx".to_string(),
            source: b"Popolare".to_string(),
            akn_id: item,
            parent: option::none<vector<u8>>(), //empty address
        }
    }

    /*
    il nuovo doc si basa sul doc vecchio 
        -> new_id = new id
        -> new_version = old.increaseVersion() -> problemi con il Tangle di iota eheh
        -> new_identificativo = old.identificativo ???
        -> new_source = old.source
        -> new_url = get from input -> anche fosse il precedente modificato è un asset diverso
        -> new_parent = old.id -> in questo modo possono esistere più nuove versioni grazie al Tangle di IOTA
    */
    public(package) fun new_version(ctx: &mut TxContext, old: &Document, new_url: ItemIRI) : Document{
        return Document {
            id: object::new(ctx),
            version: old.version +1,
            identifier: old.identifier,
            source: old.source,
            akn_id: new_url,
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

    public fun to_visible(doc: &Document): VisibleDoc{
        return VisibleDoc {
            //address : doc.id.to_address(),
            identifier : doc.identifier,
            parent: doc.parent.get_with_default(vector[]),
            source: doc.source,
            akn_id: akn_ontology::item::get_IRI(&doc.akn_id),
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

    //constructor
    public fun create_new_doc(ctx: &mut TxContext, addressList: address){ 
        transfer::public_transfer(Document{
            id: object::new(ctx),
            version: 0,
            identificativo: b"C.000".to_string(),
            body: b"This is a first test".to_string(),
            source: b"Popolare".to_string(),
            akn_id: b"to define".to_string(),
        }, addressList)
    }

    */

}