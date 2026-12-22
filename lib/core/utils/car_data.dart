import 'package:get/get.dart';
export 'vehicle_specs_data.dart';

const List<String> allManufactureCountries = [
  'Germany (European)',
  'Japan (Asian)',
  'USA (American)',
  'South Korea (Asian)',
  'Italy (European)',
  'France (European)',
  'UK (British)',
  'China (Chinese)',
  'Sweden (European)',
  'Spain (European)',
  'Czech Republic (European)',
  'India (Asian)',
  'Malaysia (Asian)',
  'Russia (European)',
  'Other',
];

const List<String> allPartCategories = [
  'Engine Parts',
  'Oils & Lubricants',
  'Brake System',
  'Suspension',
  'Body Parts',
  'Electrical',
  'Transmission',
  'Cooling & AC',
  'Filters & Fluids',
  'Accessories',
  'Wheels & Tires',
];

final Map<String, List<String>> countryBrands = {
  'Germany (European)': [
    'Volkswagen', 'BMW', 'Mercedes-Benz', 'Audi', 'Porsche', 'Opel', 'Smart', 'Maybach', 'Alpina', 'Brabus',
    'Borgward', 'Ruf', 'Gumpert', 'Wiesmann', 'Artega', 'Bitter', 'Melkus', 'Yes!', 'Carlsson', 'Mansory',
    'Novitec', 'ABT', 'AC Schnitzer', 'TechArt', 'Lorinser', 'Hamann', 'Arden', 'Geiger', 'Gemballa', '9ff',
    'Irmscher', 'Hartge', 'Steinmetz', 'Oettinger', 'MTM', 'Rieger', 'Prior Design', 'Startech', 'Kicherer', 'Inden',
    'Heico', 'Wheelsandmore', 'G-Power', 'Lumma', 'Apollo', 'Isdera', 'Adler', 'Auto Union', 'Wanderer', 'Horch'
  ],
  'Japan (Asian)': [
    'Toyota', 'Honda', 'Nissan', 'Mazda', 'Subaru', 'Suzuki', 'Mitsubishi', 'Lexus', 'Infiniti', 'Acura',
    'Daihatsu', 'Isuzu', 'Mitsuoka', 'Hino', 'UD Trucks', 'Yamaha', 'Kawasaki', 'Dome', 'Tommykaira', 'Aspark',
    'Autozam', 'Eunos', 'Efini', 'Prince', 'Tama', 'Ohta', 'Suminoe', 'Cony', 'Hope', 'Chiyoda',
    'Datsun', 'Scion', 'Tajima', 'GLM', 'FOMM', 'Kanto', 'Toyota Auto Body', 'Aichi', 'Shin Meiwa', 'Kurgan',
    'Takayanagi', 'Muji', 'Zero Sports', 'Sanko', 'HKS', 'RE Amemiya', 'Mugen', 'Nismo', 'TRD', 'Spoon'
  ],
  'USA (American)': [
    'Ford', 'Chevrolet', 'Dodge', 'Jeep', 'Tesla', 'Cadillac', 'GMC', 'Buick', 'Chrysler', 'Ram',
    'Lincoln', 'Rivian', 'Lucid', 'Fisker', 'Saleen', 'Hennessey', 'SSC', 'Panoz', 'DeLorean', 'Karma',
    'Nikola', 'Lordstown', 'Bollinger', 'Canoo', 'Aptera', 'Shelby', 'Callaway', 'Lingenfelter', 'Roush', 'Saleen Automotive',
    'Plymouth', 'Pontiac', 'Saturn', 'Hummer', 'Oldsmobile', 'Mercury', 'Eagle', 'AMC', 'Studebaker', 'Packard',
    'Hudson', 'Willys', 'DeSoto', 'Edsel', 'Kaiser', 'Frazer', 'Tucker', 'Crosley', 'Duesenberg', 'Cord'
  ],
  'South Korea (Asian)': [
    'Hyundai', 'Kia', 'Genesis', 'KG Mobility', 'SsangYong', 'Renault Korea', 'Samsung', 'Proto', 'Spirra', 'Edison Motors',
    'CT&T', 'Oullim', 'Alpheon', 'Daewoo', 'Shinjin', 'Keohwa', 'Saehan', 'Asia Motors', 'Zyle Daewoo', 'Tata Daewoo',
    'Pyeonghwa', 'Sibal', 'Saehan', 'Hyundai Precision', 'AD Motors', 'Leo Motors', 'Vanda', 'Symbol', 'KR Motors', 'Daelim'
  ],
  'Italy (European)': [
    'Fiat', 'Alfa Romeo', 'Maserati', 'Ferrari', 'Lamborghini', 'Lancia', 'Abarth', 'Pagani', 'Dallara', 'Pininfarina',
    'Zagato', 'Bertone', 'Mazzanti', 'Spada', 'Puritalia', 'Italdesign', 'ATS', 'Bizzarrini', 'Iso', 'De Tomaso',
    'Autobianchi', 'Innocenti', 'Cisitalia', 'Moretti', 'Siata', 'OSCA', 'Nardi', 'Bandini', 'Stanguellini', 'Taraschi',
    'Ermini', 'Giaur', 'Paganelli', 'Giannini', 'Fioravanti', 'Castagna', 'Casalini', 'Tazzari', 'DR Motor', 'Fornasari',
    'Covini', 'Intermeccanica', 'Qvale', 'Cizeta', 'Bugatti'
  ],
  'France (European)': [
    'Peugeot', 'Citroen', 'Renault', 'Bugatti', 'DS', 'Alpine', 'Dacia', 'Ligier', 'Microcar', 'Aixam',
    'Venturi', 'PGO', 'Hommell', 'Delage', 'Delahaye', 'Talbot', 'Simca', 'Panhard', 'Matra', 'Facel Vega',
    'Rene Bonnet', 'DB', 'Amilcar', 'Salmson', 'Hotchkiss', 'Voisin', 'Chenard-Walcker', 'Brasier', 'Lorraine-Dietrich', 'Rochet-Schneider',
    'Berliet', 'Somua', 'Latil', 'Saurer', 'Unic', 'Corre La Licorne', 'Ballot', 'Secma', 'MPM', 'Devinci',
    'Prato', 'Genty', 'Acrea', 'Mega', 'Courb', 'Mia', 'MVS', 'JDM', 'Chatenet', 'Bellier'
  ],
  'UK (British)': [
    'Aston Martin', 'Bentley', 'Jaguar', 'Land Rover', 'Lotus', 'McLaren', 'Mini', 'Rolls-Royce', 'Vauxhall', 'Morgan',
    'Caterham', 'TVR', 'Noble', 'Ariel', 'Radical', 'BAC', 'Ginetta', 'Westfield', 'Ultima', 'Bowler',
    'Bristol', 'AC', 'Zenos', 'Lister', 'MG', 'Triumph', 'Rover', 'Austin', 'Morris', 'Hillman',
    'Humber', 'Singer', 'Sunbeam', 'Wolseley', 'Riley', 'Alvis', 'Jensen', 'Reliant', 'Marcos', 'Gordon-Keeble',
    'Gilbern', 'Elva', 'Dellow', 'Daimler', 'Clan', 'Chevron', 'Berkeley', 'Allard', 'David Brown', 'Jowett'
  ],
  'China (Chinese)': [
    'BYD', 'Geely', 'Chery', 'Changan', 'GAC', 'Great Wall', 'SAIC', 'Wuling', 'Haval', 'Nio',
    'Xpeng', 'Li Auto', 'Zeekr', 'Lynk & Co', 'Hongqi', 'Baojun', 'Dongfeng', 'FAW', 'BAIC', 'JAC',
    'Foton', 'Brilliance', 'Soueast', 'Lifan', 'Zotye', 'Landwind', 'Roewe', 'MG', 'Maxus', 'Trumpchi',
    'Aion', 'Denza', 'Yangwang', 'Fang Cheng Bao', 'Avatr', 'Deepal', 'Voyah', 'M-Hero', 'IM Motors', 'Rising Auto',
    'Exeed', 'Jetour', 'iCar', 'Omoda', 'Jaecoo', 'Tank', 'Wey', 'Ora', 'Poer', 'Euler'
  ],
  'Sweden (European)': [
    'Volvo', 'Saab', 'Polestar', 'Koenigsegg', 'Lynk & Co'
  ],
  'Spain (European)': [
    'SEAT', 'Cupra', 'Hispano Suiza'
  ],
  'Czech Republic (European)': [
    'Skoda', 'Tatra'
  ],
  'India (Asian)': [
    'Tata', 'Mahindra', 'Maruti Suzuki', 'Force Motors'
  ],
  'Malaysia (Asian)': [
    'Proton', 'Perodua'
  ],
  'Russia (European)': [
    'Lada', 'UAZ', 'GAZ', 'Moskvitch', 'Aurus'
  ],
};

final Map<String, List<String>> brandArabicAliases = {
  // Japan
  'Toyota': ['تويوتا', 'تويو', 'toyota'],
  'Honda': ['هوندا', 'هوند', 'honda'],
  'Nissan': ['نيسان', 'نيس', 'nissan'],
  'Mazda': ['مازدا', 'مازد', 'mazda'],
  'Subaru': ['سوبارو', 'subaru'],
  'Suzuki': ['سوزوكي', 'suzuki'],
  'Mitsubishi': ['ميتسوبيشي', 'ميتسو', 'mitsubishi'],
  'Lexus': ['لكزس', 'لكسز', 'lexus'],
  'Infiniti': ['انفينيتي', 'انفنتي', 'infiniti'],
  'Acura': ['أكورا', 'اكورا', 'acura'],
  'Daihatsu': ['ديهاتسو', 'daihatsu'],
  'Isuzu': ['ايسوزو', 'isuzu'],

  // South Korea
  'Hyundai': ['هيونداي', 'هونداي', 'hyundai'],
  'Kia': ['كيا', 'kia'],
  'Genesis': ['جينيسيس', 'جنسيس', 'genesis'],
  'SsangYong': ['سانغ يونغ', 'سانج يونج', 'ssangyong'],
  'Daewoo': ['دايو', 'daewoo'],

  // Germany
  'Volkswagen': ['فولكس', 'فولكسواجن', 'فولكس واجن', 'volkswagen', 'vw'],
  'BMW': ['بي ام', 'بي ام دبليو', 'بيمو', 'bmw'],
  'Mercedes-Benz': ['مرسيدس', 'بنز', 'mercedes', 'mercedes-benz', 'mercedes benz'],
  'Audi': ['اودي', 'audi'],
  'Porsche': ['بورش', 'بورشه', 'porsche'],
  'Opel': ['اوبل', 'opel'],
  'Smart': ['سمارت', 'smart'],
  'Maybach': ['مايباخ', 'maybach'],
  'Alpina': ['البينا', 'alpina'],
  'Brabus': ['برابوس', 'brabus'],

  // USA
  'Ford': ['فورد', 'ford'],
  'Chevrolet': ['شفروليه', 'شيفروليه', 'شفر', 'chevrolet', 'chevy'],
  'GMC': ['جمس', 'جي ام سي', 'gmc'],
  'Jeep': ['جيب', 'jeep'],
  'Dodge': ['دوج', 'دودج', 'dodge'],
  'Cadillac': ['كاديلاك', 'كادي', 'cadillac'],
  'Tesla': ['تسلا', 'تيسلا', 'tesla'],
  'Chrysler': ['كرايسلر', 'chrysler'],
  'Ram': ['رام', 'ram'],
  'Lincoln': ['لينكون', 'لينكولن', 'lincoln'],
  'Rivian': ['ريفيان', 'rivian'],
  'Lucid': ['لوسيد', 'lucid'],
  'Hummer': ['همر', 'hummer'],

  // Italy
  'Fiat': ['فيات', 'fiat'],
  'Alfa Romeo': ['الفا روميو', 'ألفا روميو', 'alfa romeo'],
  'Maserati': ['مازيراتي', 'maserati'],
  'Ferrari': ['فيراري', 'ferrari'],
  'Lamborghini': ['لامبورغيني', 'لامبورجيني', 'lamborghini'],
  'Abarth': ['ابارث', 'abarth'],
  'Lancia': ['لانشيا', 'lancia'],
  'Pagani': ['باغاني', 'باجاني', 'pagani'],

  // France
  'Peugeot': ['بيجو', 'peugeot'],
  'Citroen': ['ستروين', 'سيتروين', 'citroen'],
  'Renault': ['رينو', 'renault'],
  'Bugatti': ['بوغاتي', 'بوجاتي', 'bugatti'],
  'DS': ['دي اس', 'ds'],
  'Alpine': ['الباين', 'alpine'],
  'Dacia': ['داسيا', 'داشيا', 'dacia'],

  // UK
  'Mini': ['ميني', 'ميني كوبر', 'mini'],
  'Aston Martin': ['استون مارتن', 'aston martin'],
  'Bentley': ['بنتلي', 'bentley'],
  'Rolls-Royce': ['رولز رويس', 'رولز', 'rolls-royce'],
  'Jaguar': ['جاكوار', 'جغوار', 'jaguar'],
  'Land Rover': ['لاند روفر', 'لاندروفر', 'land rover'],
  'Range Rover': ['رنج روفر', 'رنج', 'range rover'],
  'Lotus': ['لوتس', 'lotus'],
  'McLaren': ['ماكلارين', 'مكلارين', 'mclaren'],
  'Vauxhall': ['فوكسهول', 'vauxhall'],

  // China
  'BYD': ['بي واي دي', 'byd'],
  'Geely': ['جيلي', 'geely'],
  'Chery': ['شيري', 'chery'],
  'Changan': ['شانجان', 'changan'],
  'Haval': ['هافال', 'haval'],
  'MG': ['ام جي', 'mg'],
  'Nio': ['نيو', 'nio'],
  'Xpeng': ['اكس بينج', 'xpeng'],
  'Li Auto': ['لي اوتو', 'li auto'],
  'Zeekr': ['زيكر', 'zeekr'],
  'Hongqi': ['هونغ تشي', 'hongqi']
};

final Map<String, List<String>> brandModels = {
  'Toyota': ['Corolla', 'Camry', 'RAV4', 'Land Cruiser', 'Hilux', 'Yaris', 'Prius', 'Prado', 'Avalon', 'Fortuner', 'Supra', 'Tacoma', 'Tundra', 'Sienna', 'Highlander', 'C-HR', 'Crown', 'Corolla Cross', 'Venza', 'Sequoia', '4Runner', '86', 'GR86'],
  'Honda': ['Civic', 'Accord', 'CR-V', 'Pilot', 'City', 'HR-V', 'Odyssey', 'Fit', 'Jazz', 'Prelude', 'S2000', 'Insight', 'Ridgeline', 'Passport', 'Brio'],
  'Nissan': ['Sunny', 'Sentra', 'Maxima', 'Altima', 'Patrol', 'X-Trail', 'Pathfinder', 'Qashqai', 'Murano', 'GT-R', '370Z', 'Kicks', 'Micra', 'Juke', 'Navara', 'Patrol Safari', 'Z', 'Ariya', 'Terra', 'Rogue', 'Frontier'],
  'Mazda': ['Mazda 3', 'Mazda 6', 'CX-5', 'CX-30', 'CX-9', 'MX-5 Miata', 'RX-7', 'RX-8', 'CX-90', 'CX-3', 'BT-50', 'CX-50', 'CX-60', 'CX-80', 'Mazda2'],
  'Subaru': ['Impreza', 'Forester', 'Outback', 'WRX', 'BRZ', 'Legacy', 'Crosstrek', 'Ascent', 'XV', 'Solterra'],
  'Suzuki': ['Swift', 'Jimny', 'Vitara', 'Baleno', 'Alto', 'Ertiga', 'Dzire', 'Ciaz', 'S-Cross', 'Grand Vitara', 'Ignis', 'Celerio'],
  'Mitsubishi': ['Lancer', 'Pajero', 'Outlander', 'ASX', 'Eclipse Cross', 'Mirage', 'Triton', 'L200', 'Montero', 'Montero Sport', 'Attrage', 'Xpander'],
  'Lexus': ['LS', 'ES', 'RX', 'LX', 'GX', 'IS', 'GS', 'NX', 'UX', 'LC', 'RC', 'TX', 'RZ', 'LM'],
  'Infiniti': ['Q50', 'Q60', 'QX50', 'QX60', 'QX80', 'QX55', 'G35', 'G37', 'QX70', 'FX35'],
  'Acura': ['MDX', 'RDX', 'TLX', 'Integra', 'NSX', 'ILX', 'TSX', 'ZDX'],
  'Daihatsu': ['Charade', 'Terios', 'Sirion', 'Mira', 'Copen', 'Rocky', 'Tanto', 'Xenia'],
  'Isuzu': ['D-Max', 'MU-X', 'Trooper', 'Rodeo', 'N-Series'],
  'Volkswagen': ['Golf', 'Passat', 'Tiguan', 'Polo', 'Touareg', 'Jetta', 'Beetle', 'Arteon', 'ID.3', 'ID.4', 'ID.5', 'ID.Buzz', 'Transporter', 'Amarok', 'Scirocco', 'T-Roc', 'T-Cross', 'Taigo', 'Teramont', 'Caddy', 'Atlas'],
  'BMW': ['3 Series', '5 Series', 'X5', '7 Series', 'X3', 'X6', '1 Series', 'M3', 'M5', 'X1', 'X7', 'i4', 'iX', '2 Series', '4 Series', '8 Series', 'Z4', 'X4', 'XM', 'i7'],
  'Mercedes-Benz': ['C-Class', 'E-Class', 'S-Class', 'GLE', 'GLC', 'G-Class', 'A-Class', 'CLA', 'EQA', 'EQS', 'GLA', 'Vito', 'Actros', 'B-Class', 'CLS', 'GLB', 'GLS', 'SL', 'EQE', 'EQV', 'Sprinter'],
  'Audi': ['A4', 'A6', 'Q5', 'A3', 'Q7', 'A8', 'Q3', 'Q8', 'TT', 'R8', 'e-tron', 'A5', 'A7', 'Q2', 'e-tron GT', 'RS6', 'RS3', 'RS7'],
  'Porsche': ['911', 'Cayenne', 'Panamera', 'Macan', 'Taycan', 'Boxster', 'Cayman', '718 Boxster', '718 Cayman', 'Carrera GT', '918 Spyder'],
  'Opel': ['Corsa', 'Astra', 'Insignia', 'Mokka', 'Grandland', 'Crossland', 'Karl', 'Adam', 'Zafira', 'Combo', 'Vivaro'],
  'Smart': ['Fortwo', 'Forfour', '#1', '#3'],
  'Maybach': ['57', '62', 'S-Class Maybach', 'GLS Maybach'],
  'Alpina': ['B3', 'B4', 'B5', 'B7', 'B8', 'XB7', 'D3', 'D4', 'D5'],
  'Brabus': ['Rocket', 'G-Class Brabus', '800', '900', 'Shadow'],
  'Ford': ['F-150', 'Mustang', 'Explorer', 'Focus', 'Fiesta', 'Escape', 'Edge', 'Ranger', 'Fusion', 'EcoSport', 'Expedition', 'Bronco', 'Mustang Mach-E', 'Territory', 'Transit', 'Super Duty', 'Taurus', 'Mondeo'],
  'Chevrolet': ['Tahoe', 'Silverado', 'Cruze', 'Malibu', 'Captiva', 'Corvette', 'Camaro', 'Suburban', 'Spark', 'Equinox', 'Trailblazer', 'Bolt', 'Blazer', 'Trax', 'Colorado', 'Spin', 'Groove', 'Traverse', 'Impala'],
  'GMC': ['Sierra', 'Yukon', 'Acadia', 'Terrain', 'Canyon', 'Hummer EV'],
  'Jeep': ['Grand Cherokee', 'Wrangler', 'Cherokee', 'Compass', 'Renegade', 'Gladiator', 'Grand Wagoneer', 'Avenger', 'Patriot'],
  'Dodge': ['Charger', 'Challenger', 'Durango', 'Neon', 'Ram', 'Dart', 'Hornet', 'Journey', 'Grand Caravan'],
  'Tesla': ['Model S', 'Model 3', 'Model X', 'Model Y', 'Cybertruck', 'Roadster'],
  'Cadillac': ['Escalade', 'CTS', 'ATS', 'CT4', 'CT5', 'CT6', 'XT4', 'XT5', 'XT6', 'Lyriq', 'Celestiq'],
  'Buick': ['Regal', 'Enclave', 'Encore', 'Envision', 'Lacrosse', 'Envista'],
  'Chrysler': ['300', 'Pacifica', 'Voyager', 'Aspen', 'PT Cruiser', 'Town & Country', 'Sebring'],
  'Ram': ['1500', '2500', '3500', 'ProMaster', 'RAM TRX'],
  'Lincoln': ['Navigator', 'Aviator', 'Nautilus', 'Corsair', 'Town Car', 'MKZ', 'Continental'],
  'Rivian': ['R1T', 'R1S', 'EDV'],
  'Lucid': ['Air', 'Gravity'],
  'Hummer': ['H1', 'H2', 'H3', 'H2 SUT', 'EV'],
  'Hyundai': ['Elantra', 'Sonata', 'Accent', 'Tucson', 'Santa Fe', 'Creta', 'Kona', 'Palisade', 'i10', 'i20', 'i30', 'Veloster', 'Azera', 'Ioniq 5', 'Ioniq 6', 'Staria', 'Tuscani', 'Genesis Coupe'],
  'Kia': ['Rio', 'Cerato', 'Optima', 'K5', 'Sportage', 'Sorento', 'Picanto', 'Soul', 'Carnival', 'Stinger', 'Pegas', 'Telluride', 'Sonet', 'Seltos', 'EV6', 'EV9', 'K3', 'K8', 'K900', 'Cadenza', 'Forte'],
  'Genesis': ['G70', 'G80', 'G90', 'GV70', 'GV80', 'GV60', 'GV70 Electrified'],
  'SsangYong': ['Rexton', 'Korando', 'Tivoli', 'Musso', 'Torres', 'Actyon', 'Kyron', 'Chairman'],
  'KG Mobility': ['Torres', 'Rexton', 'Tivoli', 'Korando', 'Musso'],
  'Daewoo': ['Lanos', 'Matiz', 'Nubira', 'Lacetti', 'Leganza', 'Tosca', 'Cielo', 'Espero'],
  'Fiat': ['500', 'Tipo', 'Panda', 'Punto', 'Ducato', '500X', '500L', 'Argo', 'Cronos', 'Pulse', 'Fastback', 'Doblo'],
  'Alfa Romeo': ['Giulia', 'Stelvio', 'Giulietta', 'Mito', 'Tonale', '4C', '8C Spider', 'Brera', '159'],
  'Maserati': ['Ghibli', 'Quattroporte', 'Levante', 'MC20', 'Grecale', 'GranTurismo', 'GranCabrio'],
  'Ferrari': ['488', 'F8 Tributo', 'SF90', 'Portofino', 'Roma', '812 Superfast', 'LaFerrari', 'Purosangue', '296 GTB', 'Enzo', '458 Italia', 'California'],
  'Lamborghini': ['Aventador', 'Huracan', 'Urus', 'Gallardo', 'Murcielago', 'Diablo', 'Countach', 'Revuelto'],
  'Abarth': ['595', '695', '124 Spider', 'Pulse Abarth', 'Fastback Abarth', '500'],
  'Lancia': ['Ypsilon', 'Delta', 'Thema', 'Stratos', 'Flavia'],
  'Pagani': ['Zonda', 'Huayra', 'Utopia'],
  'Peugeot': ['206', '207', '208', '307', '308', '508', '2008', '3008', '5008', '108', '301', '408', 'Rifter', 'Partner', 'Boxer', '206/207'],
  'Citroen': ['C3', 'C4', 'C5', 'Berlingo', 'Jumper', 'C3 Aircross', 'C4 Cactus', 'C5 Aircross', 'C-Elysee', 'Jumpy'],
  'Renault': ['Clio', 'Megane', 'Logan', 'Duster', 'Captur', 'Kadjar', 'Symbol', 'Kwid', 'Fluence', 'Koleos', 'Austral', 'Arkana', 'Zoe', 'Scenic', 'Trafic', 'Master', 'Talisman', 'Twingo'],
  'Bugatti': ['Veyron', 'Chiron', 'Divo', 'Centodieci', 'Mistral', 'Bolide'],
  'DS': ['DS 3', 'DS 4', 'DS 7', 'DS 9', 'DS 3 Crossback', 'DS 7 Crossback'],
  'Alpine': ['A110', 'A290', 'A310', 'A610'],
  'Dacia': ['Sandero', 'Duster', 'Logan', 'Spring', 'Jogger', 'Lodgy', 'Dokker'],
  'Mini': ['Cooper', 'Countryman', 'Clubman', 'Paceman', 'Cooper S', 'One', 'John Cooper Works'],
  'Aston Martin': ['Vantage', 'DB11', 'DBS', 'DBX', 'Vanquish', 'DB12', 'Valhalla', 'Valkyrie', 'Rapide'],
  'Bentley': ['Continental GT', 'Flying Spur', 'Bentayga', 'Mulsanne', 'Azure', 'Brooklands'],
  'Jaguar': ['XF', 'XJ', 'F-Pace', 'E-Pace', 'I-Pace', 'F-Type', 'XE', 'S-Type', 'X-Type'],
  'Land Rover': ['Range Rover', 'Range Rover Sport', 'Defender', 'Discovery', 'Range Rover Evoque', 'Range Rover Velar', 'Discovery Sport', 'Freelander', 'Evoque'],
  'Lotus': ['Elise', 'Exige', 'Evora', 'Emira', 'Eletre', 'Evija'],
  'McLaren': ['720S', '570S', 'GT', 'Artura', 'P1', 'Senna', '750S', '650S', '600LT', 'Speedtail'],
  'Rolls-Royce': ['Phantom', 'Ghost', 'Wraith', 'Cullinan', 'Dawn', 'Spectre'],
  'Vauxhall': ['Corsa', 'Astra', 'Insignia', 'Mokka', 'Grandland', 'Crossland', 'Combo', 'Zafira'],
  'BYD': ['F3', 'Song', 'Qin', 'Han', 'Tang', 'Seagull', 'Dolphin', 'Atto 3', 'Seal', 'Chazor', 'Song Plus', 'Yuan Plus'],
  'Geely': ['Emgrand', 'Coolray', 'Tugella', 'Monjaro', 'Okavango', 'Geometry C', 'Binray', 'Azkarra', 'Preface'],
  'Chery': ['Tiggo 7', 'Tiggo 8', 'Arrizo 6', 'QQ', 'Tiggo 2', 'Tiggo 4', 'Tiggo 7 Pro', 'Tiggo 8 Pro', 'Omoda 5', 'Tiggo', 'Arrizo'],
  'Changan': ['Alsvin', 'CS35', 'CS75', 'UNI-K', 'UNI-T', 'UNI-V', 'Eado', 'CS85', 'CS95', 'Hunter'],
  'MG': ['MG 5', 'MG 6', 'MG ZS', 'MG HS', 'MG RX5', 'MG RX8', 'MG GT', 'MG ONE', 'MG 4 EV', 'MG Cyberster', 'MG3', 'ZS', 'HS'],
  'Haval': ['H6', 'Jolion', 'Dargo', 'H9', 'F7', 'H2'],
  'Nio': ['ES6', 'ES8', 'ET5', 'ET7', 'EC6', 'EC7', 'EP9', 'EL6', 'EL7'],
  'Xpeng': ['G3', 'P7', 'P5', 'G9', 'G6', 'X9'],
  'Li Auto': ['L7', 'L8', 'L9', 'ONE', 'MEGA'],
  'Zeekr': ['001', '009', 'X', '007'],
  'Lynk & Co': ['01', '02', '03', '05', '06', '08', '09'],
  'Hongqi': ['H5', 'H9', 'HS5', 'E-HS9', 'HS3', 'HS7', 'HQ9'],
  'Pontiac': ['Firebird', 'Grand Am', 'G6'],
  'Oldsmobile': ['Cutlass', 'Alero'],
  'Plymouth': ['Voyager', 'Barracuda'],
  'Datsun': ['GO', 'redi-GO'],
  'DS Automobiles': ['DS3', 'DS4', 'DS7'],
  'Volvo': ['XC90', 'XC60', 'S60', 'V60', 'XC40'],
  'Saab': ['9-3', '9-5'],
  'SEAT': ['Ibiza', 'Leon', 'Ateca', 'Arona'],
  'Skoda': ['Octavia', 'Fabia', 'Superb', 'Kodiaq', 'Karoq'],
  'Proton': ['Saga', 'X70', 'Persona'],
  'Perodua': ['Myvi', 'Axia', 'Bezza'],
  'Tata': ['Nexon', 'Harrier', 'Tiago', 'Safari', 'Punch', 'Altroz'],
  'Mahindra': ['Scorpio', 'XUV700', 'Thar', 'Bolero', 'XUV300'],
  'Maruti Suzuki': ['Swift', 'Baleno', 'Brezza', 'Dzire', 'Ertiga', 'Jimny'],
  'Great Wall': ['Haval H6', 'Poer', 'Wingle 5', 'Wingle 7', 'Cannon'],
  'Jetour': ['X70', 'X70 Plus', 'X90', 'X90 Plus', 'Dashing', 'T2', 'Traveller'],
  'Omoda': ['C5', 'E5', 'Omoda 5'],
  'Jaecoo': ['J7', 'J8'],
  'Exeed': ['TXL', 'VX', 'LX', 'RX'],
  'Tank': ['300', '400', '500', '700'],
  'GAC': ['GS3', 'GS4', 'GS5', 'GS8', 'GA4', 'GA6', 'GA8', 'Emkoo', 'Empow', 'M8'],
  'Trumpchi': ['GS3', 'GS4', 'GS8', 'Empow', 'Emkoo', 'M8'],
  'Dongfeng': ['AX7', 'Shine', 'Shine Max', 'Huge', 'Mage', 'Rich 6', 'S50'],
  'FAW': ['Bestune T77', 'Bestune T99', 'Bestune B70', 'Bestune T33', 'X40'],
  'BAIC': ['X35', 'X55', 'X7', 'BJ40', 'BJ80', 'U5 Plus'],
  'JAC': ['J7', 'JS3', 'JS4', 'JS6', 'T6', 'T8', 'S3', 'S4'],
  'Maxus': ['D60', 'D90', 'T60', 'T70', 'T90', 'G10', 'G50', 'V80'],
  'Foton': ['Tunland', 'Sauvana', 'View'],
  'Soueast': ['DX3', 'DX5', 'DX7', 'DX8', 'A5'],
  'Brilliance': ['V3', 'V5', 'V6', 'V7', 'H330', 'H530'],
  'Lifan': ['X50', 'X60', 'X70', '320', '520', '620', '820'],
  'Zotye': ['T600', 'T700', 'SR7', 'SR9', 'Z300'],
  'Polestar': ['Polestar 1', 'Polestar 2', 'Polestar 3', 'Polestar 4'],
  'Cupra': ['Formentor', 'Leon', 'Born', 'Ateca', 'Terramar', 'Tavascan'],
  'Lada': ['Niva', 'Granta', 'Vesta', 'Largus', 'Priora', '2107', 'Kalina'],
  'UAZ': ['Patriot', 'Hunter', 'Pickup', 'Profi'],
  'GAZ': ['Gazelle', 'Sobol', 'Volga'],
  'Range Rover': ['Range Rover', 'Range Rover Sport', 'Evoque', 'Velar'],
};

final Map<String, List<String>> bikeCountryBrands = {
  'Germany (European)': ['BMW Motorrad', 'KTM', 'MZ', 'Simson', 'Horex', 'Sommer'],
  'Japan (Asian)': ['Honda', 'Yamaha', 'Kawasaki', 'Suzuki'],
  'USA (American)': ['Harley-Davidson', 'Indian', 'Zero', 'Victory', 'Buell', 'Cleveland CycleWerks'],
  'South Korea (Asian)': ['Hyosung', 'Daelim', 'KR Motors'],
  'Italy (European)': ['Ducati', 'Aprilia', 'Moto Guzzi', 'MV Agusta', 'Vespa', 'Benelli', 'Bimota', 'Cagiva', 'Laverda', 'Beta'],
  'France (European)': ['Peugeot Motocycles', 'Sherco', 'Voxan', 'Midual'],
  'UK (British)': ['Triumph', 'Norton', 'Royal Enfield', 'BSA', 'AJS', 'Matchless', 'Ariel', 'Velocette'],
  'China (Chinese)': ['CFMoto', 'Benelli', 'Zontes', 'Voge', 'Kove', 'Lifan', 'QJMotor', 'Zongshen', 'Shineray'],
  'India (Asian)': ['Royal Enfield', 'Bajaj', 'TVS', 'Hero', 'KTM'],
  'Sweden (European)': ['Husqvarna'],
  'Spain (European)': ['GasGas', 'Rieju', 'Bultaco'],
};

final Map<String, List<String>> bikeBrandModels = {
  'Honda': ['CBR1000RR', 'CBR600RR', 'CB500F', 'Africa Twin', 'Gold Wing', 'Rebel 500', 'Grom', 'Super Cub', 'Shadow', 'NC750X'],
  'Yamaha': ['YZF-R1', 'YZF-R6', 'MT-07', 'MT-09', 'MT-10', 'Ténéré 700', 'Bolt', 'XSR900', 'YZ450F', 'V-Star'],
  'Kawasaki': ['Ninja H2', 'Ninja ZX-10R', 'Ninja ZX-6R', 'Ninja 400', 'Z900', 'Z650', 'Versys 650', 'Vulcan S', 'KLX300'],
  'Suzuki': ['Hayabusa', 'GSX-R1000', 'GSX-R750', 'GSX-S750', 'SV650', 'V-Strom 650', 'Boulevard', 'DR-Z400'],
  'BMW Motorrad': ['R1250GS', 'S1000RR', 'F850GS', 'G310R', 'R nineT', 'K1600', 'S1000XR'],
  'Harley-Davidson': ['Sportster S', 'Iron 883', 'Street Glide', 'Road Glide', 'Fat Boy', 'Pan America 1250', 'Low Rider S', 'Heritage Classic'],
  'Indian': ['Scout', 'Chief', 'Chieftain', 'Roadmaster', 'FTR 1200', 'Challenger'],
  'Ducati': ['Panigale V4', 'Monster', 'Multistrada V4', 'Diavel', 'Scrambler', 'Streetfighter V4', 'Hypermotard'],
  'Aprilia': ['RSV4', 'Tuono V4', 'RS 660', 'Tuareg 660', 'SR GT'],
  'Vespa': ['Primavera', 'Sprint', 'GTS Super', 'Sei Giorni', 'Elettrica'],
  'Triumph': ['Bonneville T120', 'Street Triple', 'Speed Triple', 'Tiger 900', 'Tiger 1200', 'Rocket 3', 'Scrambler 1200'],
  'CFMoto': ['450SR', '650NK', '800MT', '700CL-X', '300NK', 'Papio'],
  'Royal Enfield': ['Classic 350', 'Meteor 350', 'Himalayan', 'Interceptor 650', 'Continental GT 650', 'Bullet 350'],
  'KTM': ['390 Duke', '890 Duke', '1290 Super Duke R', '390 Adventure', '890 Adventure', '1290 Super Adventure', 'RC 390'],
  'Benelli': ['TRK 502', 'TRK 702', 'TNT 300', 'TNT 600', 'Leoncino 500', '502C'],
  'Moto Guzzi': ['V7', 'V85 TT', 'V100 Mandello', 'Stelvio'],
  'MV Agusta': ['F3', 'Brutale 800', 'Dragster', 'Turismo Veloce'],
  'Voge': ['300R', '500DS', '525DSX', '650DSX', '900DSX'],
  'Zontes': ['310T', '350E', '350T', '125U'],
  'QJMotor': ['SRK 600', 'SRT 800', 'SRV 550'],
  'Bajaj': ['Pulsar NS200', 'Pulsar RS200', 'Dominar 400', 'Boxer 150'],
  'TVS': ['Apache RR 310', 'Apache RTR 200', 'Jupiter', 'Ntorq'],
  'Hero': ['XPulse 200', 'Splendor', 'Karizma XMR'],
  'Husqvarna': ['Svartpilen 401', 'Vitpilen 401', 'Norden 901', 'FE 350'],
  'Hyosung': ['GT250R', 'GT650R', 'GV300S'],
};

final Map<String, List<String>> truckCountryBrands = {
  'Germany (European)': ['Mercedes-Benz Trucks', 'MAN', 'Volvo Trucks', 'Scania', 'DAF', 'Neoplan', 'Setra'],
  'Japan (Asian)': ['Isuzu', 'Hino', 'Mitsubishi Fuso', 'UD Trucks'],
  'USA (American)': ['Kenworth', 'Peterbilt', 'Freightliner', 'Mack', 'International', 'Western Star', 'Oshkosh', 'Tesla Semi'],
  'South Korea (Asian)': ['Hyundai Trucks', 'Tata Daewoo'],
  'Italy (European)': ['Iveco', 'Astra'],
  'France (European)': ['Renault Trucks'],
  'UK (British)': ['Foden', 'Leyland', 'Dennis', 'ERF'],
  'China (Chinese)': ['Dongfeng Trucks', 'FAW Jiefang', 'Sinotruk', 'Foton Motor', 'Shacman', 'JAC Motors'],
  'Sweden (European)': ['Volvo Trucks', 'Scania'],
  'Czech Republic (European)': ['Tatra'],
  'India (Asian)': ['Tata', 'Ashok Leyland', 'Mahindra'],
  'Russia (European)': ['KamAZ', 'GAZ', 'Ural'],
};

final Map<String, List<String>> truckBrandModels = {
  'Mercedes-Benz Trucks': ['Actros', 'Arocs', 'Atego', 'Unimog', 'Econic', 'Zetros'],
  'MAN': ['TGX', 'TGS', 'TGM', 'TGL', 'TGE'],
  'Volvo Trucks': ['FH16', 'FH', 'FM', 'FMX', 'FE', 'FL', 'VNL', 'VNR'],
  'Scania': ['R-Series', 'S-Series', 'G-Series', 'P-Series', 'L-Series', 'XT Range'],
  'DAF': ['XG+', 'XG', 'XF', 'XD', 'XB', 'CF', 'LF'],
  'Isuzu': ['N-Series', 'F-Series', 'C-Series', 'E-Series', 'Giga', 'Forward', 'Elf'],
  'Hino': ['300 Series', '500 Series', '700 Series', 'Dutro', 'Ranger', 'Profia'],
  'Mitsubishi Fuso': ['Canter', 'Fighter', 'Super Great', 'eCanter'],
  'Kenworth': ['T680', 'T880', 'W990', 'T380', 'C500', 'K270'],
  'Peterbilt': ['Model 579', 'Model 389', 'Model 567', 'Model 520', 'Model 536', 'Model 220'],
  'Freightliner': ['Cascadia', 'M2 106', 'M2 112', '108SD', '114SD', 'eCascadia'],
  'Mack': ['Anthem', 'Pinnacle', 'Granite', 'TerraPro', 'LR', 'MD Series'],
  'International': ['LT Series', 'RH Series', 'HV Series', 'HX Series', 'MV Series', 'CV Series', 'LoneStar'],
  'Iveco': ['S-Way', 'T-Way', 'X-Way', 'Eurocargo', 'Daily', 'Stralis', 'Trakker'],
  'Renault Trucks': ['T Range', 'C Range', 'K Range', 'D Range', 'Master', 'T High'],
  'Dongfeng Trucks': ['Tianlong', 'Chenglong', 'Tianjin', 'DuoLika'],
  'FAW Jiefang': ['J7', 'J6P', 'JH6', 'J6M', 'Tiger V'],
  'Sinotruk': ['Howo', 'Sitrax', 'Howo-7', 'A7'],
  'Hyundai Trucks': ['Xcient', 'Mighty', 'Pavise', 'HD Series'],
  'UD Trucks': ['Quon', 'Croner', 'Kuzer', 'Condor'],
  'Foton Motor': ['Auman', 'Aumark', 'Ollin', 'Tunland'],
  'Shacman': ['X3000', 'X5000', 'F3000', 'H3000', 'L3000'],
  'JAC Motors': ['N-Series', 'Gallop', 'K7'],
  'Western Star': ['47X', '49X', '57X', '4900'],
  'KamAZ': ['54901', '5490', '43118', '65115', '6520'],
  'Tatra': ['Phoenix', 'Force', 'Terra'],
};

List<String> getBrandsForCountry(String country, [String vehicleType = 'Car']) {
  final type = vehicleType.trim().toLowerCase();
  final Map<String, List<String>> map;
  if (type == 'bike' || type == 'motorcycle') {
    map = bikeCountryBrands;
  } else if (type == 'truck') {
    map = truckCountryBrands;
  } else {
    map = countryBrands;
  }

  if (country.trim().isEmpty || country == 'Other') {
    final all = <String>{};
    for (final list in map.values) {
      all.addAll(list);
    }
    return all.toList()..sort();
  }
  return map[country] ?? [];
}

List<String> getModelsForBrand(String brandName, [String vehicleType = 'Car']) {
  final type = vehicleType.trim().toLowerCase();
  final cleanBrand = brandName.trim().toLowerCase();
  final Map<String, List<String>> modelsMap;
  if (type == 'bike' || type == 'motorcycle') {
    modelsMap = bikeBrandModels;
  } else if (type == 'truck') {
    modelsMap = truckBrandModels;
  } else {
    modelsMap = brandModels;
  }

  for (final entry in modelsMap.entries) {
    if (entry.key.toLowerCase() == cleanBrand ||
        cleanBrand.contains(entry.key.toLowerCase()) ||
        entry.key.toLowerCase().contains(cleanBrand)) {
      return entry.value;
    }
  }
  return [];
}

String getLocalizedSpecializations(String? specializationsRaw) {
  if (specializationsRaw == null || specializationsRaw.trim().isEmpty) {
    return 'all'.tr;
  }
  
  final items = specializationsRaw.split(',').map((s) => s.trim().toLowerCase()).toList();
  final localizedList = <String>[];
  
  for (final item in items) {
    if (item.isEmpty) continue;
    
    if (item == 'german' || item == 'ألماني' || item == 'specialization_german') {
      localizedList.add('specialization_german'.tr);
    } else if (item == 'japanese' || item == 'ياباني' || item == 'specialization_japanese') {
      localizedList.add('specialization_japanese'.tr);
    } else if (item == 'korean' || item == 'كوري' || item == 'specialization_korean') {
      localizedList.add('specialization_korean'.tr);
    } else if (item == 'american' || item == 'أمريكي' || item == 'specialization_american') {
      localizedList.add('specialization_american'.tr);
    } else if (item == 'european (other)' || item == 'أوروبي (آخر)' || item == 'european' || item == 'specialization_european') {
      localizedList.add('specialization_european'.tr);
    } else if (item == 'luxury / exotic' || item == 'فاخر / فريد' || item == 'luxury' || item == 'specialization_luxury') {
      localizedList.add('specialization_luxury'.tr);
    } else if (item == 'heavy duty' || item == 'شاحنات / معدات ثقيلة' || item == 'heavy' || item == 'specialization_heavy') {
      localizedList.add('specialization_heavy'.tr);
    } else {
      localizedList.add(item);
    }
  }
  
  return localizedList.isNotEmpty ? localizedList.join(', ') : 'all'.tr;
}
