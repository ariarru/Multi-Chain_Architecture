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

module coordinator::document{

//ogni documento potrebbe avere un parent e un vettore di figli.
//la desiderata è che vi sia un figlio solo, ma in caso di stralcio ve ne sono di più
//in caso di accorpamento più documenti hanno tutti lo stesso figlio
    use std::string::{String};
    
    public struct DocsInfo has copy, store, drop{
        alias: String,
        status: String,
        date: u64,
    }
    
    

}