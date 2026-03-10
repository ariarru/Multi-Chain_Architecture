
/// Module: publication. Define official documents and their properties
module publication::official_document{

    use std::string::{String};
    use intelligible_identity::institutional_entity::{Institution};
    use akn_ontology::item::{ItemIRI};

    public struct OfficialDocument has key, store{
        id: UID,
        iniziativa: String,
        keynoter: address,  //Identity
        classificazione: String,
        parent: address,
        children: vector<address>, //address must be LegislativeDocuments,
        author: Institution,
        akn_IRI: ItemIRI,
    }

    public struct OfficialDocumentInterface has copy, store, drop {
        iniziativa: String,
        keynoter: address,  //Identity
        classificazione: String,
        parent: address,
        children: vector<address>, //address must be LegislativeDocuments,
        author: String,
        akn_IRI: String,
    }

    // === Constructors ===
    public fun new(ctx: &mut TxContext) : OfficialDocument {
        OfficialDocument{
            //TODO: complete
        }
    }

    public fun get_interface(doc: &OfficialDocument) : OfficialDocumentInterface { //input cast a priori TODO: capire se 
        OfficialDocumentInterface{
            iniziativa: doc.iniziativa,
            keynoter: doc.keynoter,
            classificazione: doc.classificazione,
            parent: doc.parent,
            children: doc.children,
            author: doc.author,
            akn_IRI: doc.akn_IRI,
        }
    }

    // === Getters ===
    public(package) fun iniziativa(doc: &OfficialDocument) : String {
        doc.iniziativa
    }
    public(package) fun classificazione(doc: &OfficialDocument) : String {
        doc.classificazione
    }
    public(package) fun parent(doc: &OfficialDocument) : address {
        doc.parent
    }
    public(package) fun children(doc: &OfficialDocument) : vector<address> {
        doc.children
    }
    public(package) fun author(doc: &OfficialDocument) : String {
        doc.author
    }
    public(package) fun akn_IRI(doc: &OfficialDocument) : String {
        doc.akn_IRI
    }
    public(package) fun get_doc_from_address(doc: &address) : OfficialDocument {
       *doc
    }
}


