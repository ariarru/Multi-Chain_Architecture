
module utils::date_time{

    use std::string::{String};

    const EInvalidDate : u64 = 111;


    fun is_leap_year(year: u64): bool {
        if (year % 4 != 0) {
            return false
        } else if (year % 100 != 0) {
            return true
        } else if (year % 400 != 0) {
            return false
        } else {
            return true
        }
    }

    fun days_in_month(month: u64, year: u64): u64 {
        if (month == 2) {
            if (is_leap_year(year)) {
                return 29
            } else {
                return 28
            }
        } else if (month == 4 || month == 6 || month == 9 || month == 11) {
            return 30
        } else {
            return 31
        }
    }

    fun convert_milliseconds_to_date(ms: u64): vector<u64> {
        let total_days = ms / 86_400_000;
        let mut year = 1970;
        let mut days_remaining = total_days;

        // Calcola l'anno
        loop {
            let days_in_year = if (is_leap_year(year)) { 366 } else { 365 };
            if (days_remaining < days_in_year) {
                break
            };
            days_remaining = days_remaining - days_in_year;
            year = year + 1;
        };

        // Calcola il mese
        let mut month: u64 = 1;
        loop {
            let dim = days_in_month(month, year);
            if (days_remaining < dim) {
                break
            };
            days_remaining = days_remaining - dim;
            month = month + 1;
        };

        // Il giorno è il numero di giorni rimanenti + 1
        let day = days_remaining + 1;

        return vector<u64>[year, month, day]
    }

    //output format: AAAA-MM-DD
    public fun ms_to_string(ts: u64) : String{
        let infos = convert_milliseconds_to_date(ts);
        let mut date_str = infos[0].to_string();
        date_str.append(b"-".to_string());
        if(infos[1] < 10){
            date_str.append(b"0".to_string());
        };
        date_str.append(infos[1].to_string());
        date_str.append(b"-".to_string());
        if(infos[2] < 10){
            date_str.append(b"0".to_string());
        };
        date_str.append(infos[2].to_string());
        return date_str
    }

    //output format: DD month AAAA
    public fun ms_to_long_string_ita(ts: u64) : String{
        let infos = convert_milliseconds_to_date(ts);
        let mut date_str = b"".to_string();
        if(infos[2] < 10){
            date_str.append(b"0".to_string());
        };
        date_str.append(infos[2].to_string());
        date_str.append(b" ".to_string());

        let m = month_number_to_string_ita(infos[1]);
        assert!(false == utils::myutils::equals(&m, &b"error".to_string()), EInvalidDate);
        date_str.append(m);
        date_str.append(b" ".to_string());
        
        date_str.append(infos[0].to_string());

        return date_str

    }


    public fun month_number_to_string_ita(n: u64) : String{
        match(n){
            1 => b"gennaio".to_string(),
            2 => b"febbraio".to_string(),
            3 => b"marzo".to_string(),
            4 => b"aprile".to_string(),
            5 => b"maggio".to_string(),
            6 => b"giugno".to_string(), 
            7 => b"luglio".to_string(),
            8 => b"agosto".to_string(),
            9 => b"settembre".to_string(),
            10 => b"ottobre".to_string(),
            11 => b"novembre".to_string(),
            12 => b"dicembre".to_string(),
            _ => b"error".to_string()
        }
    }

    public fun month_number_to_string_eng(n: u64) : String{
        match(n){
            1 => b"january".to_string(),
            2 => b"february".to_string(),
            3 => b"march".to_string(),
            4 => b"april".to_string(),
            5 => b"may".to_string(),
            6 => b"june".to_string(), 
            7 => b"july".to_string(),
            8 => b"august".to_string(),
            9 => b"september".to_string(),
            10 => b"octobee".to_string(),
            11 => b"november".to_string(),
            12 => b"december".to_string(),
            _ => b"error".to_string()

        }
    }

    //input format: AAAA-MM-DD
    public fun string_to_ms(date_str: String): u64 {
        let divided_str = utils::myutils::split(date_str, 45);
        assert!(divided_str.length() == 3, EInvalidDate);
        
        // Parse year, month, and day from the split strings
        let year_str = divided_str[0].into_bytes();
        let month_str = divided_str[1].into_bytes();
        let day_str = divided_str[2].into_bytes();
        
        assert!(year_str.length() == 4, EInvalidDate);
        assert!(month_str.length() == 2, EInvalidDate);
        assert!(day_str.length() == 2, EInvalidDate);
        
        // Convert year string to u64
        let year : u64 = ((year_str[0] - 48) as u64) * 1000 + 
                   ((year_str[1] - 48) as u64) * 100 + 
                   ((year_str[2] - 48) as u64) * 10 + 
                   ((year_str[3] - 48) as u64);
        
        // Convert month string to u64
        let month: u64 = ((month_str[0] - 48) as u64) * 10 + 
                    ((month_str[1] - 48) as u64);
        
        // Convert day string to u64
        let day: u64 = ((day_str[0] - 48) as u64) * 10 + 
                  ((day_str[1] - 48) as u64);
        
        // Validate date components
        assert!(year >= 1970, EInvalidDate);
        assert!(month >= 1 && month <= 12, EInvalidDate);
        assert!(day >= 1 && day <= days_in_month(month, year), EInvalidDate);
        
        // Calculate total days from 1970-01-01
        let mut total_days = 0;
        
        // Add days for all years before the target year
        let mut y = 1970;
        while (y < year) {
            total_days = total_days + if (is_leap_year(y)) { 366 } else { 365 };
            y = y + 1;
        };
        
        // Add days for all months before the target month
        let mut m = 1;
        while (m < month) {
            total_days = total_days + days_in_month(m, year);
            m = m + 1;
        };
        
        // Add days for the current month (day - 1 since we start from day 1)
        total_days = total_days + (day - 1);
        
        // Convert to milliseconds (86,400,000 ms per day)
        return total_days * 86_400_000
    }
}