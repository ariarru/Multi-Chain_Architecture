/// this is the 'original' copy, which is saved inside the blockchain
module akn_ontology::item{

    use std::string::{String};
    use akn_ontology::work::{WorkIRI};
    use akn_ontology::expression::{ExpressionIRI};
    use akn_ontology::manifestation::{ManifestationIRI};
    use iota::vec_map::VecMap;

    //TODO: probably all the check referred to metadata are to be done off-chain

    public struct ItemIRI has copy, drop, store{
        work: WorkIRI,
        expression: ExpressionIRI,
        component: Option<String>,              //TODO: define and implement
        portions: vector<String>,               //TODO: define and implement
        manifestation: ManifestationIRI
    }

    // == Contrutor ==
    public fun new(workIRI: WorkIRI, expressionIRI: ExpressionIRI, manifestationIRI: ManifestationIRI): ItemIRI{ 
        ItemIRI {
            work: workIRI,
            expression: expressionIRI,
            component: option::none<String>(),
            portions: vector[],
            manifestation: manifestationIRI,
        }
    }

    //Unified constructor to build ItemIRI
    public fun new_from_vecmaps(work_info: &mut VecMap<String, String>,
                                    expression_info: &mut VecMap<String, String>,
                                    manifestation_info: &mut VecMap<String, String>) : ItemIRI {
        //create work
        let workIRI = akn_ontology::work::new_from_vecmap(work_info);
        //create expression
        let expressionIRI = akn_ontology::expression::new_from_vecmap(expression_info);
        //create manifestation
        let manifestationIRI = akn_ontology::manifestation::new_from_vecmap(manifestation_info);

        //create item and return it
        new(
            workIRI, 
            expressionIRI, 
            manifestationIRI)
    }
    

    // == Setters == 
    public fun set_component(component: String, item: &mut ItemIRI){
        item.component = option::some(component);
    }
   
    public fun set_portions(portions: vector<String>, item: &mut ItemIRI){
        item.portions = portions;
    }


    // == Getters ==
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

    public fun get_vecmap_from_item(item: &ItemIRI) : (VecMap<String, String>, VecMap<String, String>, VecMap<String, String>){
        let work : VecMap<String, String> = item.work.get_vecmap();
        let expr : VecMap<String, String> = item.expression.get_vecmap();
        let man : VecMap<String, String> = item.manifestation.get_vecmap();

        (work, expr, man)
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