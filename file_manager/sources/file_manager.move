
/// Module: file_manager
/// permette la creazione, lettura e salvataggio di nuovi documenti 
/// utili per il disegno legge
module file_manager::file_manager{
    use iota::clock::{Clock};


    //==== Constructors ====
    public fun new_file(ctx: &mut TxContext, clock: &Clock){ //da chiamare con --args '0x6'
        //crea prima nuova istanza di Contents
        //prendi data
        let now = clock.timestamp_ms();
        //crea nuovo file
    }

}




