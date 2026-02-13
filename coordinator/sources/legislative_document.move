/*
Parent
Numero identificativo del progetto di legge
Titolo
Eventuali testi disponibili
Stato dell'iter della "fase" o lettura che si sta visualizzando [0=concluso; 1=approvato; 2= in corso d'esame; 3=]
Indicazione dell'eventuale iter precedente o successivo -> questa è una rielaborazione del dossier
Iniziativa (governativa, parlamentare, ecc.)
Natura (ordinaria, costituzionale, di conversione di decreto legge, ecc.)
Dati di presentazione
Classificazione dell'atto con il tesauro di classificazione degli atti parlamentari Teseo
Relatori
Dati di assegnazione
Dati di trattazione (con indicazione di sede e date di trattazione, nome degli intervenuti, eventi procedurali).
*/

module coordinator::legislative_document{

//ogni documento potrebbe avere un parent e un vettore di figli.
//la desiderata è che vi sia un figlio solo, ma in caso di stralcio ve ne sono di più
//in caso di accorpamento più documenti hanno tutti lo stesso figlio
    use std::string::{String};
    use akn_ontology::item::{ItemIRI};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};

    public struct LegislativeDocument has key, store{
        id: UID,
        alias: String,
        hash: vector<u8>,
        date: u64,
        iniziativa: String, //dentro AKN è <docProponent>
        keynoter: address,  //Identity
        classificazione: String,
        istituzione: address,  //Institution
        akn_IRI: ItemIRI,
        status: Status
    }

    //===Constructors====
    public fun new(ctx: &mut TxContext, alias: String, time: u64, hash:vector<u8>,
                initiative: String, keynoter: address, classification: String, 
                   institution: address, workIRI: WorkIRI, expressionIRI: ExpressionIRI, status: Status 
                   ) : LegislativeDocument{
        let id = object::new(ctx);
/*TODO 
        if(std::option::is_some<vector<u8>>(&parent) && 
                    std::option::borrow(&parent).len() > 2){
                    
                    let to_check = *std::option::borrow(&parent);
                    //check alias for -B if its granpa had the same institution
                        
                }
*/

        //define manifestation as representation on chain
        let akn_IRI = akn_ontology::item::new(workIRI, 
                                            expressionIRI,
                       akn_ontology::manifestation::new(id.to_address().to_string()));
                
        let doc = LegislativeDocument{
            id: id,
            alias: alias,
            hash: hash,
            date: time,
            iniziativa: initiative,
            keynoter: keynoter,
            classificazione: classification,
            istituzione: institution,
            akn_IRI: akn_IRI,
            status: status 
        };


        doc
        
    }

    //===Getters====
    public fun alias(doc: &LegislativeDocument): String{
        doc.alias
    }
    public fun iniziativa(doc: &LegislativeDocument): String{
        doc.iniziativa
    }
    public fun date(doc: &LegislativeDocument): u64{
        doc.date
    }
    public fun keynoter(doc: &LegislativeDocument): address{
        doc.keynoter
    }
    public fun classificazione(doc: &LegislativeDocument): String{
        doc.classificazione
    }

    fun get_address(doc: &LegislativeDocument) : address{
         let doc_id =object::borrow_id(doc);
        object::id_to_address(doc_id)
    }

    public(package) fun akn_IRI(l: &LegislativeDocument) : ItemIRI {
        l.akn_IRI
    }

   //===Functions====


   //===Alias checker====


   ///=====INTERFACES=======
    use coordinator::dossier::{Dossier};

    const EStatusError: u64 = 574705; //is status in leetspeak
    
    public struct DocsInfo has copy, store, drop{
        alias: String,
        status: Status,
        date: u64,
        refers_to: address, //address must be LegislativeDocument
    }

    public enum Status has copy, store, drop{
        Approved,
        InProgress,
        Rejected(Dossier),
        Stralcio(vector<address>),
        Accorpamento(vector<address>),
        Done,
        Error(u64)
    }

    //===DocsInfo Constructors====
    public fun new_docs_info( alias: String, status: Status, time: u64, refers_to: address): DocsInfo{
        DocsInfo{
            alias: alias,
            status: status,
            date: time,
            refers_to : refers_to
        }
    }

    public fun new_docs_info_from_legislative_document(legislative_document: &LegislativeDocument): DocsInfo{
        DocsInfo{
            alias: legislative_document.alias,
            status: legislative_document.status,
            date: legislative_document.date,
            refers_to: get_address(legislative_document)
        }
    }

    //=====Getters============
    public fun get_alias(doc: &DocsInfo) : String{
        doc.alias
    } 

    //===Status Constructors====
    public(package) fun approved(): Status {Status::Approved}
    public(package) fun in_progress(): Status {Status::InProgress}
    public(package) fun rejected(dossier: Dossier): Status {Status::Rejected(dossier)}
    public(package) fun stralcio(resulting_docs: vector<address>): Status {Status::Stralcio(resulting_docs)}
    public(package) fun accorpamento(parents: vector<address>): Status {Status::Accorpamento(parents)}
    public(package) fun done(): Status {Status::Done}

    //===Getters=====
    public fun status_to_string(current: &Status) : String{
        match(current){
            Status::Approved => b"approvato".to_string(),
            Status::InProgress => b"in corso".to_string(),
            Status::Rejected(_) => b"rifiutato".to_string(),
            Status::Stralcio(_) => b"stralcio".to_string(),
            Status::Accorpamento(_) => b"accorpamento".to_string(),
            Status::Done => b"fatto".to_string(),
            Status::Error(_) => b"errore".to_string()
        }
    }
    
    #[allow(unused_variable)]
    public fun status_from_string(status: String, dossier: Option<Dossier>, stralcio: Option<vector<address>>, accorpamento: Option<vector<address>>): Status {
        let a = b"approvato".to_string();
        let c = b"in corso".to_string();
        let r = b"rifiutato".to_string();
        let s =b"stralcio".to_string();
        let acc = b"accorpamento".to_string();
        let f = b"fatto".to_string();
        match(status){
            a => Status::Approved,
            c => Status::InProgress,
            r => {assert!(option::is_some(&dossier), EStatusError); 
            Status::Rejected(option::extract(&mut dossier))},
            s => {assert!(option::is_some(&stralcio), EStatusError); 
            Status::Stralcio(option::extract(&mut stralcio))},
            acc => {assert!(option::is_some(&accorpamento), EStatusError);
            Status::Accorpamento(option::extract(&mut accorpamento))},
            f => Status::Done,
            _ => Status::Error(EStatusError)
        }
    }

    public fun get_info_stralcio(){} //TODO: implement
    public fun get_info_accorpamento(){} //TODO: implement

    //====Setters=====
    public(package) fun set_update_status(doc: &mut LegislativeDocument, status: Status){
            doc.status = status;
    }

}