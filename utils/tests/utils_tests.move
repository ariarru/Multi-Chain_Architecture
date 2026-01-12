
#[test_only]
module utils::utils_tests{
    use utils::myutils;
    //use std::debug::{print};

    #[test]
    fun test_utils() {
        let string = b"ciao".to_string();
        let str_w_dot = b"pippo:Pluto:e-Paperino".to_string();
        let results = myutils::split(
            string, 
            105 );
        //print(&b"Primo risultato".to_string());
        //print(&results);
        assert!(results[0]==b"c".to_string());
        assert!(results[1]==b"ao".to_string());

        let second_results = myutils::split(
            str_w_dot, 
            58);
        //print(&b"Secondo risultato".to_string());
        //print(&second_results);
        assert!(second_results.length()==3);
    }

    #[test]
    fun test_white_spaces(){
        let string = b"Ciao come stai?".to_string();
        let no_space = utils::myutils::remove_white_spaces(&string);
        assert!(no_space == b"Ciaocomestai?".to_string());

    }
   
   #[test]
   fun test_equals(){
    let s = b"Ciao".to_string();
    let t = b"Ciao".to_string();
    assert!(true == utils::myutils::equals(&s, &t));
   }

   #[test]
   fun test_equals_fail(){
    let s = b"Ciao".to_string();
    let t = b"i topi non avevano nipoti".to_string();
    assert!(false == utils::myutils::equals(&s, &t));
   }


   #[test]
   fun test_date_format(){
    let t = 1768224535912;
    let str = utils::date_time::ms_to_string(t);
    //print(&str);
    assert!(true == utils::myutils::equals(&str, &b"2026-01-12".to_string()));
   }
}


