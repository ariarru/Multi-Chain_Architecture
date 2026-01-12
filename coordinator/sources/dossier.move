
/*
Vettore di documenti astratti

=> Documento astratto: ha alias, stato e data 
*/
//Definiti dossier di analisi: raccolgono e illustrano dati relativi a una politica pubblica con lo scopo di contribuire alla sua conoscenza e al suo miglioramento.
//https://www.senato.it/legislature/18/leggi-e-documenti/dossier-di-documentazione/ufficio-valutazione-impatto
//"Per la natura dei loro contenuti, talvolta tutti o parte dei dossier non possono essere distribuiti se non a coloro cui sono destinati."
//https://www.senato.it/leggi-e-documenti/dossier-di-documentazione/servizio-degli-affari-internazionali 
module coordinator::dossier{
    
    use coordinator::document::DocsInfo;

    public struct Dossier has key{
        id: UID,
        documents: vector<DocsInfo>
    }

    
}