
#[test_only]
module utils::utils_tests{
    use utils::myutils;
    use std::debug::{print};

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

   #[test]
   fun test_remove_char_middle(){
    let s = b"cuore-amore".to_string();
    let s_result = utils::myutils::remove_char_from_str(&s, 45);
    assert!(true == utils::myutils::equals(&s_result, &b"cuoreamore".to_string()));
   }

    #[test]
    fun test_remove_char_first(){
        let s = b"#something".to_string();
        let s_result = utils::myutils::remove_char_from_str(&s, 35);
        assert!(true == utils::myutils::equals(&s_result, &b"something".to_string()));
    }

    #[test]
    fun test_remove_more_chars(){
        let s = b"#some#thing".to_string();
        let s_result = utils::myutils::remove_char_from_str(&s, 35);
        assert!(true == utils::myutils::equals(&s_result, &b"something".to_string()));
    }

    #[test]
    fun test_str_to_u64(){
        let s = b"12".to_string();
        let t = b"123456".to_string();
        let r = b"12000".to_string();

        let s_num =utils::myutils::string_to_u64(&s);
        assert!(option::contains(&s_num, &12));
        let t_num =utils::myutils::string_to_u64(&t);
        assert!(option::contains(&t_num, &123456));
        let r_num =utils::myutils::string_to_u64(&r);
        assert!(option::contains(&r_num, &12000));
    }

    #[test]
    fun test_date_str_to_u64(){
        //hopefully they are not crafted to match
        let d = b"2026-01-30".to_string();
        let n =utils::date_time::string_to_ms(d);
        //print(&n);
        assert!(n==1769731200000);
        let d = b"1997-12-03".to_string();
        assert!(utils::date_time::string_to_ms(d)==881107200000);
        let d = b"1986-12-25".to_string();
        assert!(utils::date_time::string_to_ms(d)==535852800000);
        let d = b"2001-04-12".to_string();
        assert!(utils::date_time::string_to_ms(d)==987033600000);
    }

    #[test]
    fun test_str_contains(){
        let s = b"Hello World".to_string();
        //check for the e
        assert!(utils::myutils::contains(&s, 101));
        //check for the W
        assert!(utils::myutils::contains(&s, 87));
        //check for f
        assert!(!utils::myutils::contains(&s, 102));


        let t = b"#testing-password".to_string();
        //checking for #
        assert!(utils::myutils::contains(&t, 35));
        //cheching for -
        assert!(utils::myutils::contains(&t, 45));
        //check for !
        assert!(!utils::myutils::contains(&t, 33));



    }
}


