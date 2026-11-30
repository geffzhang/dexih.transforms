using System;
﻿using System.Globalization;
using System.Runtime.Serialization;
using System.Text.Json.Serialization;
using CsvHelper;

namespace dexih.transforms.File
{

    /// <summary>
    /// reflects options used by the csvHelper = https://joshclose.github.io/CsvHelper/
    /// </summary>
    [DataContract]
    public record FileConfiguration
    {
        [DataMember(Order = 3)]
        public string Delimiter { get; set; } = ",";

        [DataMember(Order = 4)]
        public char Quote { get; set; } = '"';

        [DataMember(Order = 5)]
        public bool HasHeaderRecord { get; set; } = true;

        [DataMember(Order = 0)]
        public bool MatchHeaderRecord { get; set; } = true;

        /// <summary>
        /// Number of rows in at the start of the file to skip
        /// </summary>
        [DataMember(Order = 1)]
        public int SkipHeaderRows { get; set; } = 0;

        /// <summary>
        /// Set empty cells to null (otherwise set to "" value)
        /// </summary>
        [DataMember(Order = 2)]
        public bool SetWhiteSpaceCellsToNull { get; set; } = true;

        [JsonIgnore]
        internal CsvReaderOptions ReaderOptions => CsvReaderOptions.Default with
        {
            Separator = GetSeparator(),
            Quote = Quote,
            HasHeader = HasHeaderRecord,
            FormatProvider = CultureInfo.CurrentCulture
        };

        [JsonIgnore]
        internal CsvWriterOptions WriterOptions => CsvWriterOptions.Default with
        {
            Separator = GetSeparator(),
            Quote = Quote,
            HasHeader = HasHeaderRecord,
            FormatProvider = CultureInfo.CurrentCulture
        };

        private char GetSeparator()
        {
            var delimiter = Delimiter.Replace("\\t", "\t").Replace("\\n", "\n").Replace("\\r", "\r");
            if (delimiter.Length != 1)
            {
                throw new ArgumentException("The CSV delimiter must be a single character.", nameof(Delimiter));
            }

            return delimiter[0];
        }
    }

}
