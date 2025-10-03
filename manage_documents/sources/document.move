/// Main Document struct and actions
module manage_documents::document{
    use std::string::{String};
    use akn_ontology::item::{ItemIRI};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};

    // =========== Structs =============
    public struct Document has key,store{
        id:UID,
        identifier: String, //deve essere S.xxx o C.xxx
        hash: vector<u8>,
        akn_id: ItemIRI,
        parent: Option<vector<u8>>,
    }

    //Ciò del documento che può essere restituito               a chi lo vuol vedere
    public struct VisibleDoc has copy, drop{
        identifier: String,                                     //identificativo del DDL
        parent: vector<u8>,                                     //riferimento al genitore
        akn_id: String,                                         //url riferimento
    }

    // === Constructors ===
    public(package) fun new(ctx: &mut TxContext, 
                                identificativo: String, document_hash: vector<u8>,
                                akn_work: WorkIRI, akn_expression: ExpressionIRI, 
                                p: Option<vector<u8>>) : Document {  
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
            identifier: identificativo, //forma "S.xxx" o "C.xxx"
            hash: document_hash,
            akn_id: akn,
            parent: p,
        }
    }
    public(package) fun new_version(ctx: &mut TxContext, 
                                identificativo: String, document_hash: vector<u8>,
                                akn_work: WorkIRI, akn_expression: ExpressionIRI, 
                                old: &Document) : Document {  
        //get new id                                
        let item_id = object::new(ctx);
        //put the new id as the format of the document
        let manifestation = akn_ontology::manifestation::new(item_id.to_address().to_string());
        let akn= akn_ontology::item::new(akn_work, akn_expression, manifestation);
        //create the new document
        Document {
            id : item_id,
            identifier: identificativo, //forma "S.xxx" o "C.xxx"
            hash: document_hash,
            akn_id: akn,
            parent: option::some(old.hash),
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
            akn_ontology::expression::new(true), 
            manifestation);
        Document {
            id: item_id,
            identifier: b"C.xxx".to_string(),
            hash: vector::empty(),
            akn_id: akn,
            parent: option::none<vector<u8>>(), //empty address
        }
    }

    // === Getters  ===
    public(package) fun identifier(doc: &Document): String {
        doc.identifier
    }
    public fun visible_identifier(doc: &VisibleDoc): String {
        doc.identifier
    }

    public fun to_visible(doc: &Document): VisibleDoc{
        return VisibleDoc {
            //address : doc.id.to_address(),
            identifier : doc.identifier,
            parent: doc.parent.get_with_default(vector[]),
            akn_id: akn_ontology::item::get_IRI(&doc.akn_id),
        }
    }

    public fun hash(doc: &Document): vector<u8> {
        doc.hash
    }

    public fun parent(doc: &Document): vector<u8>{
        let has_parent = std::option::is_some<vector<u8>>(&doc.parent);

        if (has_parent) {
            *doc.parent.borrow()
        } else {
            vector<u8>[]
        }
    }

    public fun aknIRI(doc: &Document): String {
        akn_ontology::item::get_IRI(&doc.akn_id)
    }

}