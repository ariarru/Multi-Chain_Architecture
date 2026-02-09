/// Main Document struct and actions
module manage_documents::document{
    use std::string::{String};
    use akn_ontology::item::{ItemIRI};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};

    const EAliasNotCompliant :u64 = 4145;

    // =========== Structs =============
    public struct Document has key,store{
        id:UID,
        alias: String, //deve essere S.xxx o C.xxx
        hash: vector<u8>,
        akn_id: ItemIRI,
    }

    //Ciò del documento che può essere restituito a chi lo vuol vedere
    public struct VisibleDoc has copy, drop{
        alias: String,                                          //identificativo del DDL
        parent: address,                                     //riferimento al genitore
        akn_id: String,                                         //url riferimento
    }

    // === Constructors ===
    public(package) fun new(ctx: &mut TxContext, 
                                identificativo: String, document_hash: vector<u8>,
                                akn_work: WorkIRI, akn_expression: ExpressionIRI) : Document {  
        //assert compliance work and alias
        assert!(akn_ontology::work::check_with_alias(&identificativo, &akn_work), EAliasNotCompliant);
        
        //get new id                                
        let item_id = object::new(ctx);
        //put the new id as the format of the document
        let manifestation = akn_ontology::manifestation
                                        ::new(item_id.to_address().to_string());
        let akn= akn_ontology::item::new(
            akn_work, 
            akn_expression, 
            manifestation);
        //create the new document
        Document {
            id : item_id,
            alias: identificativo, //forma "S.xxx" o "C.xxx"
            hash: document_hash,
            akn_id: akn,
        }
    }
    public(package) fun new_version(ctx: &mut TxContext, 
                                identificativo: String, document_hash: vector<u8>,
                                akn_work: WorkIRI, akn_expression: ExpressionIRI) : Document {  
        //assert compliance work and alias
        assert!(akn_ontology::work::check_with_alias(&identificativo, &akn_work), EAliasNotCompliant);
        
        //get new id                                
        let item_id = object::new(ctx);
        //put the new id as the format of the document
        let manifestation = akn_ontology::manifestation::new(item_id.to_address().to_string());
        let akn= akn_ontology::item::new(akn_work, akn_expression, manifestation);
        //create the new document
        Document {
            id : item_id,
            alias: identificativo, //forma "S.xxx" o "C.xxx"
            hash: document_hash,
            akn_id: akn,
        }
    }

    public(package) fun new_empty_doc(ctx: &mut TxContext) : Document{
        //get new id                                
        let item_id = object::new(ctx);
        let manifestation = akn_ontology::manifestation::new(item_id.to_address().to_string());
        let akn= akn_ontology::item::new(
            akn_ontology::work::new(
                b"it".to_string(), 
                b"draft".to_string(), 
                0000000000), 
            akn_ontology::expression::new(b"ita".to_string(),false, false), 
            manifestation);
        Document {
            id: item_id,
            alias: b"C.xxx".to_string(),
            hash: vector::empty(),
            akn_id: akn,
        }
    }

    // === Getters  ===
    public(package) fun alias(doc: &Document): String {
        doc.alias
    }
    public fun visible_alias(doc: &VisibleDoc): String {
        doc.alias
    }

    public fun to_visible(doc: &Document, dw_parent: address): VisibleDoc{
        return VisibleDoc {
            //address : doc.id.to_address(),
            alias : doc.alias,
            parent: dw_parent,
            akn_id: akn_ontology::item::get_IRI(&doc.akn_id),
        }
    }

    public fun hash(doc: &Document): vector<u8> {
        doc.hash
    }

    public fun aknIRI(doc: &Document): String {
        akn_ontology::item::get_IRI(&doc.akn_id)
    }

    public fun itemIRI(doc: &Document) : ItemIRI {
        doc.akn_id
    }
}