

//Definiti dossier di analisi: raccolgono e illustrano dati relativi a una politica pubblica con lo scopo di contribuire alla sua conoscenza e al suo miglioramento.
//https://www.senato.it/legislature/18/leggi-e-documenti/dossier-di-documentazione/ufficio-valutazione-impatto
//"Per la natura dei loro contenuti, talvolta tutti o parte dei dossier non possono essere distribuiti se non a coloro cui sono destinati."
//https://www.senato.it/leggi-e-documenti/dossier-di-documentazione/servizio-degli-affari-internazionali 
#[allow(unused_field)]
module coordinator::dossier{
    
    public struct DossierWrapper has key, store{
        id: UID,
        dossier: Dossier,
        allowed: vector<address>,
    }
    //sottospecie di Document Wrapper
    public struct Dossier has copy, store, drop{
        document_hash: vector<u8>,
    }
    //IL DOSSIER POTREBBE ESSERE ANCHE SOLO UN SINGOLO FILE
    //https://www.senato.it/service/PDF/PDFServer/BGT/1446429.pdf
    
    public fun new(hash: vector<u8>) : Dossier{
        Dossier { document_hash: hash }
    }

    public fun new_with_wrap(ctx: &mut TxContext, hash: vector<u8>, people: vector<address>) : DossierWrapper{
        DossierWrapper {
            id: object::new(ctx),
            dossier : new(hash),
            allowed : people,
        }
    }
}