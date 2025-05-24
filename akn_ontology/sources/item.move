/// this is the 'original' copy, which is saved inside the blockchain

//abstract concept of the legal resource
module akn_ontology::item{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};
    use akn_ontology::manifestation::{ManifestationIRI};


    //TODO: probably all the check referred to metadata are to be done off-chain

    //Make this the document
    public struct Item has key{
        id: UID,
        akn_iri: ItemIRI,
    } 

    public struct ItemIRI has drop, store{
        work: WorkIRI,
        expression: ExpressionIRI,
        component: Option<String>, //TODO: define and implement
        portions: vector<String>, //TODO: define and implement
        manifestation: ManifestationIRI
    }

    // == Contrutor ==
    //TODO: questo deve essere o new only iri oppure creare tutto l'item, che però a questo punto è il document quindi no    
    public fun new(workIRI: WorkIRI, expressionIRI: ExpressionIRI, manifestationIRI: ManifestationIRI): ItemIRI{ 
        ItemIRI {
            work: workIRI,
            expression: expressionIRI,
            component: option::none<String>(),
            portions: vector[],
            manifestation: manifestationIRI,
        }
    }

    // == Setters == 
    public fun set_component(component: String, item: &mut ItemIRI){
        item.component = option::some(component);
    }
   
    public fun set_portions(portions: vector<String>, item: &mut ItemIRI){
        item.portions = portions;
    }


    // == Getters ==
    public fun get_full_IRI(item: &Item) : String{
        let work = item.akn_iri.work;
        let expression = item.akn_iri.expression;

        //append if present
        if(item.akn_iri.component.is_some()){
            
        };

        if(item.akn_iri.portions.length() > 0){
           
        };

        let manifestation = item.akn_iri.manifestation;
        let iri = akn_ontology::manifestation::get_IRI(
            &manifestation, 
            &expression, 
            &work);
        return iri
    }

    public fun get_IRI(itemIRI: &ItemIRI) : String{
        let work = itemIRI.work;
        let expression = itemIRI.expression;

        //append if present
        if(itemIRI.component.is_some()){
            
        };

        if(itemIRI.portions.length() > 0){
           
        };

        let manifestation = itemIRI.manifestation;
        let iri = akn_ontology::manifestation::get_IRI(
            &manifestation, 
            &expression, 
            &work);
        return iri
    }

    //getters for test, probably to remove
    public(package) fun work(itemIRI: &ItemIRI): WorkIRI{
        itemIRI.work
    } 

    public(package) fun expression(itemIRI: &ItemIRI): ExpressionIRI{
        itemIRI.expression
    } 

    public(package) fun component(itemIRI: &ItemIRI): String{
        if(itemIRI.component.is_some()){
            let vec = itemIRI.component.to_vec();
            return vec[0]
        };
        return b"".to_string()
    } 

    public(package) fun portions(itemIRI: &ItemIRI): String{
        if(itemIRI.portions.length() > 0 ){
            return b"da definire e comporre".to_string()
        };
        return b"".to_string()
    } 

    public(package) fun manifestation(itemIRI: &ItemIRI): ManifestationIRI{
        itemIRI.manifestation
    }

}