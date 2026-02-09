
/// Interface to convert documents into wanted format
/// Basic implementation
module convert::convert{

    use akn_ontology::item::{ItemIRI};
    use std::string::{String};
    use iota::event;
    use iota::vec_map::{VecMap};


    //From coordinator -> manage_documents
    public struct ToFirstLayer has copy, drop{
        alias: String,
        akn: ItemIRI,
        parent: Option<address>,

    }
    public struct DocumentLoadEvent has copy, drop {
        iter_id: ID,
        data: ToFirstLayer,
    }

    //specific function to send document from coordinator to 
    //first layer
    public fun new_event_on_coordinator(id: ID, alias: String, iri: ItemIRI, opt_parent: Option<vector<address>>){
        let mut p = option::none<address>();
        if(opt_parent.is_some()){
            if(opt_parent.borrow().length() > 1){
                //se risultato di accorpamento, mettere address di iter
                p= option::some(object::id_to_address(&id));
            }
            else if(opt_parent.borrow().length() > 0){
                p = option::some(opt_parent.borrow()[0]);
            };
        };
        
        //gestione dati per GraphQL
        event::emit(DocumentLoadEvent{
            iter_id: id,
            data: ToFirstLayer {
                alias: alias,
                akn: iri,
                parent: p,
            }
        });
    }

    //From manage_documents -> coordinator
    //info utili e necessarie per fun 
     public struct ToSecondLayer has copy, drop{
        alias: String,
        hash: vector<u8>,
        work_info: VecMap<String, String>,
        expression_info: VecMap<String, String>,
        manifestation_info: VecMap<String, String>,
        allowed_people: vector<address>,
        keynoter: address
    }
    public struct DocumentSendEvent has copy, drop {
        iter_id: ID,
        data: ToSecondLayer,
    }

    public fun signal_doc_to_coordinator(iter: address, //info relative all'iter -> da recuperare dentro coordinator
                                        alias: String, hash: vector<u8>, akn_iri: ItemIRI, 
                                         allowed_people: vector<address>, keynoter_addr: address){
       
       let (work_info, expression_info, manifestation_info) = akn_ontology::item::get_vecmap_from_item(&akn_iri);
       
        //gestione dati per GraphQL
        event::emit(DocumentSendEvent{
            iter_id: object::id_from_address(iter),
            data: ToSecondLayer {
            alias: alias,
            hash: hash,
            work_info: work_info,
            expression_info: expression_info,
            manifestation_info: manifestation_info,
            allowed_people: allowed_people, //giusto che vengano specificate perchè l'evento si aziona a seguito di una richiesta
            keynoter: keynoter_addr
            },
        });
    }

}


