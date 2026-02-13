module coordinator::wrapper{
    
    use coordinator::legislative_document::{LegislativeDocument, DocsInfo, Status};

    const ELegislativeDocumentAccessDenied : u64 = 401;

    public struct LegislativeDocumentWrapper has key{
        id: UID,
        doc: LegislativeDocument,
        accessList: vector<address>,
        parent: Option<vector<address>>,
        children: Option<vector<address>>, //address must be LegislativeDocuments,
        iter: address
    }

    //=====Constructors=====
    public fun new(ctx: &mut TxContext, doc: LegislativeDocument, accessList: vector<address>, 
                    parent: Option<vector<address>>, children: Option<vector<address>>, iter: address) {
        let instance = LegislativeDocumentWrapper {
            id: object::new(ctx),
            doc: doc,
            accessList: accessList,
            parent: parent,
            children: children,
            iter: iter
        };
        transfer::share_object(instance);
    }

    //per ora ritorna un'interfaccia, poi vediamo
    public fun access_doc(ctx: &mut TxContext, wrapper: &LegislativeDocumentWrapper) : DocsInfo {
        //Zero Trust policy: c
        let sender = tx_context::sender(ctx);
        assert!(wrapper.accessList.contains(&sender), ELegislativeDocumentAccessDenied);
        //return docs info
        coordinator::legislative_document::new_docs_info_from_legislative_document(&wrapper.doc)
    }

    //===Setters===
    public fun update_status(ctx: &mut TxContext, wrapper: &mut LegislativeDocumentWrapper, new_status: Status){
        let sender = tx_context::sender(ctx);
        assert!(wrapper.accessList.contains(&sender), ELegislativeDocumentAccessDenied);

        coordinator::legislative_document::set_update_status( &mut wrapper.doc, new_status);
    }

    //===Functions====
    //check if person is within the allowed people list
    public fun is_allowed(wrap: &mut LegislativeDocumentWrapper, person: &address): bool{
        return std::vector::contains(&wrap.accessList, person)
    }
}