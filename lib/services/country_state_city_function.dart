List<String> getCountries() {
  return ['India'];
}

List<String> loadStatesForCountry(String country) {
  List<String> availableStates = [];
  if (country == 'India') {
    availableStates = [
      // States
      'Gujarat',
      'Andhra Pradesh',
      'Arunachal Pradesh',
      'Assam',
      'Bihar',
      'Chhattisgarh',
      'Goa',
      'Haryana',
      'Himachal Pradesh',
      'Jharkhand',
      'Karnataka',
      'Kerala',
      'Madhya Pradesh',
      'Maharashtra',
      'Manipur',
      'Meghalaya',
      'Mizoram',
      'Nagaland',
      'Odisha',
      'Punjab',
      'Rajasthan',
      'Sikkim',
      'Tamil Nadu',
      'Telangana',
      'Tripura',
      'Uttar Pradesh',
      'Uttarakhand',
      'West Bengal',
      'Andaman and Nicobar Islands',
      'Chandigarh',
      'Dadra and Nagar Haveli and Daman and Diu',
      'Delhi',
      'Jammu and Kashmir',
      'Ladakh',
      'Lakshadweep',
      'Puducherry',
    ];
  } else {
    availableStates = [];
  }
  return availableStates;
}

List<String> loadCitiesForState(String country, String state) {
  List<String> availableCities = [];
  if (country == 'India') {
    switch (state) {
      case 'Andhra Pradesh':
        availableCities = [
          'Visakhapatnam',
          'Vijayawada',
          'Guntur',
          'Nellore',
          'Kurnool',
          'Rajahmundry',
          'Tirupati',
          'Kadapa',
          'Anantapur',
          'Chittoor',
          'Eluru',
          'Ongole',
          'Nandyal',
          'Machilipatnam',
          'Adoni',
          'Tenali',
          'Chilakaluripet',
          'Proddatur',
          'Hindupur',
          'Madanapalle',
        ];
        break;
      case 'Arunachal Pradesh':
        availableCities = [
          'Itanagar',
          'Naharlagun',
          'Pasighat',
          'Tezpur',
          'Dibrugarh',
          'Tinsukia',
          'Jorhat',
          'Bongaigaon',
          'Dhubri',
          'Diphu',
          'North Lakhimpur',
          'Tezpur',
          'Nagaon',
          'Barpeta',
          'Guwahati',
        ];
        break;
      case 'Assam':
        availableCities = [
          'Guwahati',
          'Silchar',
          'Dibrugarh',
          'Jorhat',
          'Nagaon',
          'Tinsukia',
          'Tezpur',
          'Bongaigaon',
          'Dhubri',
          'Diphu',
          'North Lakhimpur',
          'Barpeta',
          'Goalpara',
          'Sivasagar',
          'Karimganj',
        ];
        break;
      case 'Bihar':
        availableCities = [
          'Patna',
          'Gaya',
          'Bhagalpur',
          'Muzaffarpur',
          'Darbhanga',
          'Purnia',
          'Arrah',
          'Begusarai',
          'Katihar',
          'Munger',
          'Chhapra',
          'Bettiah',
          'Saharsa',
          'Sasaram',
          'Hajipur',
        ];
        break;
      case 'Chhattisgarh':
        availableCities = [
          'Raipur',
          'Bhilai',
          'Bilaspur',
          'Korba',
          'Rajnandgaon',
          'Durg',
          'Raigarh',
          'Jagdalpur',
          'Ambikapur',
          'Chirmiri',
          'Dhamtari',
          'Mahasamund',
          'Kawardha',
          'Janjgir',
          'Kanker',
        ];
        break;
      case 'Goa':
        availableCities = [
          'Panaji',
          'Margao',
          'Vasco da Gama',
          'Mapusa',
          'Ponda',
          'Bicholim',
          'Curchorem',
          'Sanquelim',
          'Quepem',
          'Canacona',
        ];
        break;
      case 'Gujarat':
        availableCities = [
          'Surat',
          'Ahmedabad',
          'Vadodara',
          'Rajkot',
          'Bhavnagar',
          'Jamnagar',
          'Junagadh',
          'Gandhinagar',
          'Nadiad',
          'Morbi',
          'Surendranagar',
          'Bharuch',
          'Anand',
          'Navsari',
          'Valsad',
          'Palanpur',
          'Veraval',
          'Porbandar',
          'Godhra',
          'Himmatnagar',
        ];
        break;
      case 'Haryana':
        availableCities = [
          'Gurgaon',
          'Faridabad',
          'Panipat',
          'Ambala',
          'Yamunanagar',
          'Rohtak',
          'Hisar',
          'Karnal',
          'Sonipat',
          'Panchkula',
          'Sirsa',
          'Bhiwani',
          'Kaithal',
          'Rewari',
          'Jind',
        ];
        break;
      case 'Himachal Pradesh':
        availableCities = [
          'Shimla',
          'Dharamshala',
          'Solan',
          'Mandi',
          'Palampur',
          'Una',
          'Chamba',
          'Nahan',
          'Baddi',
          'Parwanoo',
          'Kullu',
          'Manali',
          'Kangra',
          'Hamirpur',
          'Bilaspur',
        ];
        break;
      case 'Jharkhand':
        availableCities = [
          'Ranchi',
          'Jamshedpur',
          'Dhanbad',
          'Bokaro',
          'Deoghar',
          'Phusro',
          'Hazaribagh',
          'Giridih',
          'Ramgarh',
          'Medininagar',
          'Chirkunda',
          'Gumia',
          'Mango',
          'Adityapur',
          'Sahibganj',
        ];
        break;
      case 'Karnataka':
        availableCities = [
          'Bangalore',
          'Mysore',
          'Hubli',
          'Mangalore',
          'Belgaum',
          'Gulbarga',
          'Davanagere',
          'Bellary',
          'Bijapur',
          'Shimoga',
          'Tumkur',
          'Raichur',
          'Bidar',
          'Hospet',
          'Hassan',
          'Gadag',
          'Udupi',
          'Chitradurga',
          'Kolar',
          'Mandya',
        ];
        break;
      case 'Kerala':
        availableCities = [
          'Thiruvananthapuram',
          'Kochi',
          'Kozhikode',
          'Thrissur',
          'Kollam',
          'Palakkad',
          'Malappuram',
          'Kannur',
          'Kasaragod',
          'Alappuzha',
          'Pathanamthitta',
          'Kottayam',
          'Idukki',
          'Wayanad',
          'Ernakulam',
        ];
        break;
      case 'Madhya Pradesh':
        availableCities = [
          'Bhopal',
          'Indore',
          'Gwalior',
          'Jabalpur',
          'Ujjain',
          'Sagar',
          'Dewas',
          'Satna',
          'Ratlam',
          'Rewa',
          'Murwara',
          'Singrauli',
          'Burhanpur',
          'Khandwa',
          'Chhindwara',
          'Morena',
          'Bhind',
          'Guna',
          'Shivpuri',
          'Vidisha',
        ];
        break;
      case 'Maharashtra':
        availableCities = [
          'Mumbai',
          'Pune',
          'Nagpur',
          'Nashik',
          'Aurangabad',
          'Solapur',
          'Amravati',
          'Kolhapur',
          'Sangli',
          'Malegaon',
          'Latur',
          'Dhule',
          'Ahmednagar',
          'Chandrapur',
          'Parbhani',
          'Ichalkaranji',
          'Jalgaon',
          'Bhusawal',
          'Panvel',
          'Ulhasnagar',
          'Lonavla',
          'Satara',
          'Beed',
          'Yavatmal',
          'Kamptee',
        ];
        break;
      case 'Manipur':
        availableCities = [
          'Imphal',
          'Thoubal',
          'Bishnupur',
          'Churachandpur',
          'Ukhrul',
          'Senapati',
          'Tamenglong',
          'Chandel',
          'Jiribam',
          'Kakching',
        ];
        break;
      case 'Meghalaya':
        availableCities = [
          'Shillong',
          'Tura',
          'Jowai',
          'Nongstoin',
          'Baghmara',
          'Williamnagar',
          'Nongpoh',
          'Mairang',
          'Mawkyrwat',
          'Resubelpara',
        ];
        break;
      case 'Mizoram':
        availableCities = [
          'Aizawl',
          'Lunglei',
          'Saiha',
          'Champhai',
          'Kolasib',
          'Serchhip',
          'Mamit',
          'Lawngtlai',
          'Saitual',
          'Hnahthial',
        ];
        break;
      case 'Nagaland':
        availableCities = [
          'Kohima',
          'Dimapur',
          'Mokokchung',
          'Tuensang',
          'Wokha',
          'Mon',
          'Phek',
          'Zunheboto',
          'Kiphire',
          'Longleng',
          'Peren',
          'Noklak',
        ];
        break;
      case 'Odisha':
        availableCities = [
          'Bhubaneswar',
          'Cuttack',
          'Rourkela',
          'Berhampur',
          'Sambalpur',
          'Puri',
          'Balasore',
          'Bhadrak',
          'Baripada',
          'Jharsuguda',
          'Bargarh',
          'Kendujhar',
          'Baleshwar',
          'Dhenkanal',
          'Angul',
        ];
        break;
      case 'Punjab':
        availableCities = [
          'Ludhiana',
          'Amritsar',
          'Jalandhar',
          'Patiala',
          'Bathinda',
          'Mohali',
          'Batala',
          'Pathankot',
          'Moga',
          'Abohar',
          'Malerkotla',
          'Khanna',
          'Phagwara',
          'Muktsar',
          'Barnala',
        ];
        break;
      case 'Rajasthan':
        availableCities = [
          'Jaipur',
          'Jodhpur',
          'Udaipur',
          'Kota',
          'Bikaner',
          'Ajmer',
          'Bharatpur',
          'Alwar',
          'Bhilwara',
          'Ganganagar',
          'Kishangarh',
          'Beawar',
          'Sikar',
          'Pali',
          'Hanumangarh',
          'Chittorgarh',
          'Tonk',
          'Jhunjhunu',
          'Baran',
          'Dholpur',
        ];
        break;
      case 'Sikkim':
        availableCities = [
          'Gangtok',
          'Namchi',
          'Mangan',
          'Gyalshing',
          'Ravangla',
          'Singtam',
          'Rangpo',
          'Jorethang',
          'Pelling',
          'Lachen',
        ];
        break;
      case 'Tamil Nadu':
        availableCities = [
          'Chennai',
          'Coimbatore',
          'Madurai',
          'Tiruchirappalli',
          'Salem',
          'Tirunelveli',
          'Tiruppur',
          'Erode',
          'Vellore',
          'Thoothukkudi',
          'Dindigul',
          'Thanjavur',
          'Ranipet',
          'Sivakasi',
          'Karur',
          'Udhagamandalam',
          'Hosur',
          'Nagercoil',
          'Kanchipuram',
          'Cuddalore',
        ];
        break;
      case 'Telangana':
        availableCities = [
          'Hyderabad',
          'Warangal',
          'Nizamabad',
          'Khammam',
          'Karimnagar',
          'Ramagundam',
          'Mahbubnagar',
          'Nalgonda',
          'Adilabad',
          'Suryapet',
          'Miryalaguda',
          'Tadepalligudem',
          'Kadapa',
          'Sangareddy',
          'Nirmal',
        ];
        break;
      case 'Tripura':
        availableCities = [
          'Agartala',
          'Dharmanagar',
          'Udaipur',
          'Ambassa',
          'Kailashahar',
          'Belonia',
          'Khowai',
          'Teliamura',
          'Sabroom',
          'Amarpur',
        ];
        break;
      case 'Uttar Pradesh':
        availableCities = [
          'Lucknow',
          'Kanpur',
          'Ghaziabad',
          'Agra',
          'Meerut',
          'Varanasi',
          'Allahabad',
          'Bareilly',
          'Aligarh',
          'Moradabad',
          'Saharanpur',
          'Gorakhpur',
          'Firozabad',
          'Jhansi',
          'Muzaffarnagar',
          'Mathura',
          'Shahjahanpur',
          'Rampur',
          'Modinagar',
          'Hapur',
        ];
        break;
      case 'Uttarakhand':
        availableCities = [
          'Dehradun',
          'Haridwar',
          'Roorkee',
          'Kashipur',
          'Rudrapur',
          'Haldwani',
          'Rishikesh',
          'Ramnagar',
          'Pithoragarh',
          'Manglaur',
          'Nainital',
          'Mussoorie',
          'Almora',
          'Bageshwar',
          'Champawat',
        ];
        break;
      case 'West Bengal':
        availableCities = [
          'Kolkata',
          'Asansol',
          'Siliguri',
          'Durgapur',
          'Bardhaman',
          'Malda',
          'Bahraich',
          'Habra',
          'Kharagpur',
          'Shantipur',
          'Dankuni',
          'Dhulian',
          'Ranaghat',
          'Haldia',
          'Raiganj',
          'Krishnanagar',
          'Nabadwip',
          'Medinipur',
          'Jalpaiguri',
          'Balurghat',
        ];
        break;
      // Union Territories
      case 'Andaman and Nicobar Islands':
        availableCities = [
          'Port Blair',
          'Diglipur',
          'Mayabunder',
          'Rangat',
          'Car Nicobar',
          'Nancowry',
          'Katchal',
          'Campbell Bay',
          'Hut Bay',
          'Long Island',
        ];
        break;
      case 'Chandigarh':
        availableCities = [
          'Chandigarh',
          'Manimajra',
          'Daria',
          'Kaimbwala',
          'Kharar',
        ];
        break;
      case 'Dadra and Nagar Haveli and Daman and Diu':
        availableCities = [
          'Silvassa',
          'Daman',
          'Diu',
          'Naroli',
          'Masat',
          'Amli',
          'Khanvel',
          'Dadra',
          'Kachigam',
          'Rakholi',
        ];
        break;
      case 'Delhi':
        availableCities = [
          'New Delhi',
          'Central Delhi',
          'North Delhi',
          'South Delhi',
          'East Delhi',
          'West Delhi',
          'North East Delhi',
          'North West Delhi',
          'South East Delhi',
          'South West Delhi',
          'Shahdara',
          'Karol Bagh',
          'Paharganj',
          'Connaught Place',
          'Lajpat Nagar',
        ];
        break;
      case 'Jammu and Kashmir':
        availableCities = [
          'Srinagar',
          'Jammu',
          'Anantnag',
          'Baramulla',
          'Sopore',
          'Kathua',
          'Udhampur',
          'Punch',
          'Rajauri',
          'Kishtwar',
          'Doda',
          'Ramban',
          'Reasi',
          'Samba',
          'Ganderbal',
        ];
        break;
      case 'Ladakh':
        availableCities = [
          'Leh',
          'Kargil',
          'Drass',
          'Nubra',
          'Zanskar',
          'Changthang',
          'Suru Valley',
          'Aryan Valley',
          'Dah Hanu',
          'Turtuk',
        ];
        break;
      case 'Lakshadweep':
        availableCities = [
          'Kavaratti',
          'Agatti',
          'Amini',
          'Andrott',
          'Bitra',
          'Chetlat',
          'Kadmat',
          'Kalpeni',
          'Kiltan',
          'Minicoy',
        ];
        break;
      case 'Puducherry':
        availableCities = [
          'Puducherry',
          'Karaikal',
          'Mahe',
          'Yanam',
          'Ozhukarai',
          'Villianur',
          'Bahour',
          'Nettapakkam',
          'Ariyankuppam',
          'Mannadipet',
        ];
        break;
      default:
        availableCities = [];
    }
  } else {
    availableCities = [];
  }
  return availableCities;
}
