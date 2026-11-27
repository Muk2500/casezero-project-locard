using System;
using System.Security.Cryptography;
using System.Text;

namespace ProjectLocard
{
    public static class SecurityHelper
    {
        public static string ComputeSha256(string rawData)
        {
            if (rawData == null) return string.Empty;

            using (var sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(rawData));
                var sb = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    sb.Append(bytes[i].ToString("x2"));
                }
                return sb.ToString();
            }
        }
    }
}
