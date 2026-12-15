using System;
using System.Collections.Generic;
using System.Text;
using Newtonsoft.Json;

namespace APIVerve.API.DTCLookup
{
    /// <summary>
    /// Query options for the DTC Lookup API
    /// </summary>
    public class DTCLookupQueryOptions
    {
        /// <summary>
        /// The OBD-II trouble code: P, B, C or U followed by four characters, for example P0301, U0100 or P2BAC. A VAG (VW, Audi, SEAT, Skoda, Cupra) 5-digit code is also accepted, for example 00532, or 16684 for P0300, and so are a BMW hex fault code such as 2A82 or 480A14 (with make=BMW, MINI or Rolls-Royce) a Porsche control-unit code such as 00C102 (with make=Porsche), a Mercedes-Benz truck code such as 4642 (with make=Mercedes-Benz Trucks), a Tesla alert id such as BMS_a001, a Renault DF number such as DF001 (with make=Renault), a PSA hex code such as 7150 (with make=Peugeot, Citroën or DS), a truck or bus code in its maker's format such as 03813 (MAN), 0111 (Iveco), EMS 53 (Scania), MID 128 PID 84 (Volvo or Renault Trucks) or BS 1234 (Daimler Buses), a motorcycle service code such as 1-1 (Honda Motorcycles) or C11 (Suzuki Motorcycles), and a J1939 fault as SPN 110 FMI 0, 110-0, 110/0 or SPN 110. A 2-digit UDS failure type may follow the code, for example P0420-13
        /// </summary>
        [JsonProperty("code")]
        public string Code { get; set; }

        /// <summary>
        /// The vehicle make, for carmaker-specific codes, for example Ford, Chevrolet, Toyota, Hyundai, BYD, Porsche, Peugeot or Land Rover. Brands that share a code list answer from it, so Audi, SEAT and Skoda use the Volkswagen list , Lexus uses Toyota's, Kia uses Hyundai's , Citroën and DS use Peugeot's, MINI and Rolls-Royce use BMW's, Dacia uses Renault's, Lynk & Co uses Geely's, Roewe and Maxus use MG's, Lancia uses Fiat's, Vauxhall is Opel, and Renault Trucks and Volvo Trucks share theirs. Trucks, buses and motorcycles have their own makes, for example MAN, Scania, Volvo Trucks, Daimler Buses (or Setra), Honda Motorcycles and Yamaha. Required for BMW hex codes, Porsche control-unit codes, Mercedes-Benz truck codes, Renault DF numbers, PSA hex codes and the truck, bus and motorcycle formats
        /// </summary>
        [JsonProperty("make")]
        public string Make { get; set; }

        /// <summary>
        /// Language of the title, description, causes and symptoms of generic codes
        /// </summary>
        [JsonProperty("lang")]
        public string Lang { get; set; }
    }
}
