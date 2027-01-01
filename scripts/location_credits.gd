extends RefCounted
## Stock image credits are offline and individually discoverable from Settings.
const BSD_NOTICE := "Copyright © 2005 J. P. Fagerback (The author).\nRedistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:\n1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.\n2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.\n3. Neither the name of The author nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.\nThis software is provided by The author and contributors \"as is\" and any express or implied warranties, including, but not limited to, the implied warranties of merchantability and fitness for a particular purpose are disclaimed. In no event shall The author and contributors be liable for any direct, indirect, incidental, special, exemplary, or consequential damages (including, but not limited to, procurement of substitute goods or services; loss of use, data, or profits; or business interruption) however caused and on any theory of liability, whether in contract, strict liability, or tort (including negligence or otherwise) arising in any way out of the use of this software, even if advised of the possibility of such damage."
const RECORDS := [
  {
    "world": 0,
    "level": 2,
    "name": "Hedeby",
    "title": "Wikingerhaeuser Haithabu.jpg",
    "artist": "Kai-Erik Ballak",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Wikingerhaeuser_Haithabu.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 0,
    "level": 3,
    "name": "Skåne",
    "title": "Ales Stenar from pole camera.jpg",
    "artist": "Wikimalte",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Ales_Stenar_from_pole_camera.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 0,
    "level": 4,
    "name": "Jelling",
    "title": "Runesten i Jelling.jpg",
    "artist": "Alicudi",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Runesten_i_Jelling.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 0,
    "level": 5,
    "name": "Ribe",
    "title": "RibeVue.jpg",
    "artist": "Hjart",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:RibeVue.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 0,
    "level": 6,
    "name": "Uppsala",
    "title": "The Royal Mounds of Gamla Uppsala in Sweden (2024-07-21).jpg",
    "artist": "Carl L. Thunberg för Föreningen Kulturarvsbilder",
    "license": "CC BY 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:The_Royal_Mounds_of_Gamla_Uppsala_in_Sweden_(2024-07-21).jpg",
    "license_url": "https://creativecommons.org/licenses/by/4.0"
  },
  {
    "world": 0,
    "level": 7,
    "name": "Kaupang",
    "title": "Kaupang, Vestfold view 22jun2005.jpg",
    "artist": "J. P. Fagerback",
    "license": "BSD 3-Clause",
    "source": "https://commons.wikimedia.org/wiki/File:Kaupang,_Vestfold_view_22jun2005.jpg",
    "license_url": "https://opensource.org/license/bsd-3-clause"
  },
  {
    "world": 0,
    "level": 8,
    "name": "Oseberg",
    "title": "Osebergskipet 2016.jpg",
    "artist": "Petter Ulleland",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Osebergskipet_2016.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 0,
    "level": 9,
    "name": "Gotland",
    "title": "Rauks (3881539849).jpg",
    "artist": "allen watkin from London, UK",
    "license": "CC BY-SA 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:Rauks_(3881539849).jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/2.0"
  },
  {
    "world": 0,
    "level": 10,
    "name": "Trelleborg",
    "title": "Trelleborg airphoto.JPG",
    "artist": "Thue C. Leibrandt",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Trelleborg_airphoto.JPG",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 0,
    "level": 11,
    "name": "Roskilde",
    "title": "View of Viking Ship Museum from Roskilde Fjord.jpg",
    "artist": "Jami430",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:View_of_Viking_Ship_Museum_from_Roskilde_Fjord.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 0,
    "level": 12,
    "name": "Borg",
    "title": "Lofotr 01.jpg",
    "artist": "Jorge Andrade from Rio de Janeiro, Brazil",
    "license": "CC BY 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:Lofotr_01.jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.0"
  },
  {
    "world": 1,
    "level": 2,
    "name": "Saqqara",
    "title": "Sakkara 01.jpg",
    "artist": "Olaf Tausch",
    "license": "CC BY 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Sakkara_01.jpg",
    "license_url": "https://creativecommons.org/licenses/by/3.0"
  },
  {
    "world": 1,
    "level": 3,
    "name": "Memphis",
    "title": "Memphis200401.JPG",
    "artist": "No machine-readable author provided. Neithsabes assumed (based on copyright claims).",
    "license": "Public domain",
    "source": "https://commons.wikimedia.org/wiki/File:Memphis200401.JPG",
    "license_url": "https://commons.wikimedia.org/wiki/File:Memphis200401.JPG"
  },
  {
    "world": 1,
    "level": 4,
    "name": "Dahshur",
    "title": "Bent Pyramid 曲折金字塔 - panoramio.jpg",
    "artist": "lienyuan lee",
    "license": "CC BY 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Bent_Pyramid_%E6%9B%B2%E6%8A%98%E9%87%91%E5%AD%97%E5%A1%94_-_panoramio.jpg",
    "license_url": "https://creativecommons.org/licenses/by/3.0"
  },
  {
    "world": 1,
    "level": 5,
    "name": "Abydos",
    "title": "Abydos Tempel Sethos I. 17.JPG",
    "artist": "Olaf Tausch",
    "license": "CC BY 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Abydos_Tempel_Sethos_I._17.JPG",
    "license_url": "https://creativecommons.org/licenses/by/3.0"
  },
  {
    "world": 1,
    "level": 6,
    "name": "Dendera",
    "title": "Dendera Temple.jpg",
    "artist": "Bernard Gagnon",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Dendera_Temple.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 1,
    "level": 7,
    "name": "Karnak",
    "title": "Luxor Karnak-Tempel 2016-03-21 Große Säulenhalle 02.jpg",
    "artist": "Djehouty",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Luxor_Karnak-Tempel_2016-03-21_Gro%C3%9Fe_S%C3%A4ulenhalle_02.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 1,
    "level": 8,
    "name": "Luxor",
    "title": "Luxor Temple at night, Luxor, Egypt.jpg",
    "artist": "Vyacheslav Argenberg",
    "license": "CC BY 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Luxor_Temple_at_night,_Luxor,_Egypt.jpg",
    "license_url": "https://creativecommons.org/licenses/by/4.0"
  },
  {
    "world": 1,
    "level": 9,
    "name": "Valley of Kings",
    "title": "Luxor, West Bank, Valley of Kings, overview, Egypt, Oct 2004.jpg",
    "artist": "Photo: Przemyslaw \" Blueshade \" Idzkiewicz.",
    "license": "CC BY-SA 2.5",
    "source": "https://commons.wikimedia.org/wiki/File:Luxor,_West_Bank,_Valley_of_Kings,_overview,_Egypt,_Oct_2004.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/2.5"
  },
  {
    "world": 1,
    "level": 10,
    "name": "Edfu",
    "title": "Temple Edfou Egypte.jpg",
    "artist": "Patrick.reb",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Temple_Edfou_Egypte.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 1,
    "level": 11,
    "name": "Philae",
    "title": "1977 bis 1980 wurde die Tempel auf der Insel Philae auf die höher gelegene Insel Agilka versetzt. 01.jpg",
    "artist": "Holger Uwe Schmitt",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:1977_bis_1980_wurde_die_Tempel_auf_der_Insel_Philae_auf_die_h%C3%B6her_gelegene_Insel_Agilka_versetzt._01.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 1,
    "level": 12,
    "name": "Abu Simbel",
    "title": "Abu Simbel Temple May 30 2007.jpg",
    "artist": "Than217 at English Wikipedia",
    "license": "Public domain",
    "source": "https://commons.wikimedia.org/wiki/File:Abu_Simbel_Temple_May_30_2007.jpg",
    "license_url": "https://commons.wikimedia.org/wiki/File:Abu_Simbel_Temple_May_30_2007.jpg"
  },
  {
    "world": 2,
    "level": 2,
    "name": "Anyang",
    "title": "Yinxu - 殷墟 (5066622415).jpg",
    "artist": "tak.wing",
    "license": "CC BY-SA 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:Yinxu_-_%E6%AE%B7%E5%A2%9F_(5066622415).jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/2.0"
  },
  {
    "world": 2,
    "level": 3,
    "name": "Xi’an",
    "title": "51714-Terracota-Army.jpg",
    "artist": "xiquinhosilva",
    "license": "CC BY 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:51714-Terracota-Army.jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.0"
  },
  {
    "world": 2,
    "level": 4,
    "name": "Luoyang",
    "title": "27427-Luoyang (49067744628).jpg",
    "artist": "xiquinhosilva",
    "license": "CC BY 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:27427-Luoyang_(49067744628).jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.0"
  },
  {
    "world": 2,
    "level": 5,
    "name": "Dunhuang",
    "title": "Jiucenglou of Mogao Caves.jpg",
    "artist": "慕尼黑啤酒",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Jiucenglou_of_Mogao_Caves.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 2,
    "level": 6,
    "name": "Nanjing",
    "title": "Zhonghua-gate-of-Nanjing.JPG",
    "artist": "Ryu, Cheol",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Zhonghua-gate-of-Nanjing.JPG",
    "license_url": "http://creativecommons.org/licenses/by-sa/3.0/"
  },
  {
    "world": 2,
    "level": 7,
    "name": "Nara",
    "title": "Tōdai-ji Kon-dō.jpg",
    "artist": "Wiiii",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:T%C5%8Ddai-ji_Kon-d%C5%8D.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 2,
    "level": 8,
    "name": "Kyoto",
    "title": "Golden Pavilion Kinkaku-ji water mirror 2024.jpg",
    "artist": "Nacaru",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Golden_Pavilion_Kinkaku-ji_water_mirror_2024.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 2,
    "level": 9,
    "name": "Gyeongju",
    "title": "Gyeongju - King Tomb Park - panoramio.jpg",
    "artist": "dokaspar",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Gyeongju_-_King_Tomb_Park_-_panoramio.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 2,
    "level": 10,
    "name": "Buyeo",
    "title": "오층석탑과 정림사지 전경2.jpg",
    "artist": "문화재청",
    "license": "KOGL Type 1",
    "source": "https://commons.wikimedia.org/wiki/File:%EC%98%A4%EC%B8%B5%EC%84%9D%ED%83%91%EA%B3%BC_%EC%A0%95%EB%A6%BC%EC%82%AC%EC%A7%80_%EC%A0%84%EA%B2%BD2.jpg",
    "license_url": "https://www.kogl.or.kr/info/licenseType1.do"
  },
  {
    "world": 2,
    "level": 11,
    "name": "Kaesong",
    "title": "Nam Gate in Kaesong (5063812320).jpg",
    "artist": "David Stanley from Nanaimo, Canada",
    "license": "CC BY 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:Nam_Gate_in_Kaesong_(5063812320).jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.0"
  },
  {
    "world": 2,
    "level": 12,
    "name": "Hōryū-ji",
    "title": "Horyu-ji11s3200.jpg",
    "artist": "663highland",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Horyu-ji11s3200.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 3,
    "level": 2,
    "name": "Moon Vault",
    "title": "'Cathedral' in Waitomo Cave.jpg",
    "artist": "Karora",
    "license": "Public domain",
    "source": "https://commons.wikimedia.org/wiki/File:%27Cathedral%27_in_Waitomo_Cave.jpg",
    "license_url": "https://commons.wikimedia.org/wiki/File:%27Cathedral%27_in_Waitomo_Cave.jpg"
  },
  {
    "world": 3,
    "level": 3,
    "name": "Lost Archive",
    "title": "Austria - Admont Abbey Library - 1307.jpg",
    "artist": "Jorge Royan",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Austria_-_Admont_Abbey_Library_-_1307.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 3,
    "level": 4,
    "name": "Star Chamber",
    "title": "Crab Nebula.jpg",
    "artist": "NASA , ESA , J. Hester and A. Loll (Arizona State University)",
    "license": "Public domain",
    "source": "https://commons.wikimedia.org/wiki/File:Crab_Nebula.jpg",
    "license_url": "https://commons.wikimedia.org/wiki/File:Crab_Nebula.jpg"
  },
  {
    "world": 3,
    "level": 5,
    "name": "Echo Sanctum",
    "title": "Cisterna Basílica, Estambul, Turquía, 2024-09-28, DD 58-60 HDR.jpg",
    "artist": "Diego Delso",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Cisterna_Bas%C3%ADlica,_Estambul,_Turqu%C3%ADa,_2024-09-28,_DD_58-60_HDR.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 3,
    "level": 6,
    "name": "Mirror Hall",
    "title": "Chateau Versailles Galerie des Glaces.jpg",
    "artist": "Myrabella",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Chateau_Versailles_Galerie_des_Glaces.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 3,
    "level": 7,
    "name": "Celestial Well",
    "title": "Steps of Chand Baori step-well.jpg",
    "artist": "Arpita Roy08",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Steps_of_Chand_Baori_step-well.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 3,
    "level": 8,
    "name": "Obsidian Gate",
    "title": "Fingal's Cave Interior.jpg",
    "artist": "Thecheeseistalking99",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Fingal%27s_Cave_Interior.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  },
  {
    "world": 3,
    "level": 9,
    "name": "Oracle Vault",
    "title": "017 Cave 16, Colonnaned Hall (34141160892).jpg",
    "artist": "Photo Dharma from Sadao, Thailand",
    "license": "CC BY 2.0",
    "source": "https://commons.wikimedia.org/wiki/File:017_Cave_16,_Colonnaned_Hall_(34141160892).jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.0"
  },
  {
    "world": 3,
    "level": 10,
    "name": "Aether Library",
    "title": "Strahov Theological Hall, Prague - 7565.jpg",
    "artist": "Jorge Royan",
    "license": "CC BY-SA 3.0",
    "source": "https://commons.wikimedia.org/wiki/File:Strahov_Theological_Hall,_Prague_-_7565.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/3.0"
  },
  {
    "world": 3,
    "level": 11,
    "name": "Time Observatory",
    "title": "Jantar Mantar in Jaipur giant sundial.jpg",
    "artist": "Frank J. Genova",
    "license": "CC BY 2.5",
    "source": "https://commons.wikimedia.org/wiki/File:Jantar_Mantar_in_Jaipur_giant_sundial.jpg",
    "license_url": "https://creativecommons.org/licenses/by/2.5"
  },
  {
    "world": 3,
    "level": 12,
    "name": "Eternal Archive",
    "title": "Long Room Interior, Trinity College Dublin, Ireland - Diliff.jpg",
    "artist": "Diliff",
    "license": "CC BY-SA 4.0",
    "source": "https://commons.wikimedia.org/wiki/File:Long_Room_Interior,_Trinity_College_Dublin,_Ireland_-_Diliff.jpg",
    "license_url": "https://creativecommons.org/licenses/by-sa/4.0"
  }
]
