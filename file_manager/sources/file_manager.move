
/// Module: file_manager
/// permette la creazione, lettura e salvataggio di nuovi documenti 
/// utili per il disegno legge
module file_manager::file_manager{
    use iota::clock::{Clock};
    use file_manager::documents::{Contents, Document};
    //use intelligible_identity::intelligible_identity::{Identity};

    //const ESenderNotAuthorized :u64 = 404;

    //==== Constructors ====
    public fun new_file(ctx: &mut TxContext, clock: &Clock, identity: address){ //da chiamare con --args '0x6'
        //crea prima nuova istanza di Contents
        //TODO: creare costruttori anche qui per ogni valore di Contents?
        //Zero Trust
        //assert!(intelligible_identity::, ESenderNotAuthorized);

        //prendi data
        let now = clock.timestamp_ms();
        let type_doc  = file_manager::documents::new_relazione(
            b"Camera".to_string(), 
            now, 
            b"Protocollo".to_string(), 
            identity); // TODO: fix when understant Identity

        //crea nuovo file
        file_manager::documents::new(ctx, type_doc);
    }

    //==== Getters ====
    public fun get_file(ctx: &mut TxContext, file: &Document) : &Contents{
        //Zero Trust 
        let sender = tx_context::sender(ctx);
        assert!(sender == @0xA12); //fix

        file_manager::documents::get_contents(file)
    }

    //==== Setters =====
    public fun save_new_version(ctx: &mut TxContext, old_doc: &Document, content: Contents){
        //TODO: capisci da dove prendere contents
        file_manager::documents::new_version(ctx, content, old_doc);
    }



}




