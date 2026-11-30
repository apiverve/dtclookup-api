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
        /// The OBD-II trouble code: P, B, C or U followed by four characters, for example P0301, U0100 or P2BAC. A VAG (VW, Audi, SEAT, Skoda, Cupra) 5-digit code is also accepted, for example 00532, or 16684 for P0300, and so is a Tesla alert id such as BMS_a001. A 2-digit UDS failure type may follow the code, for example P0420-13
        /// </summary>
        [JsonProperty("code")]
        public string Code { get; set; }

        /// <summary>
        /// The vehicle make, for carmaker-specific codes, for example Ford, Chevrolet, Toyota, Hyundai, Peugeot or Land Rover. Brands that share a code list answer from it, so Audi, SEAT and Skoda use the Volkswagen list , Lexus uses Toyota's, Kia uses Hyundai's and Citroën and DS use Peugeot's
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
