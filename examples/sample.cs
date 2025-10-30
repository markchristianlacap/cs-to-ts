using System;
using System.Collections.Generic;

namespace Examples
{
    // Simple user class
    public class User
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Email { get; set; }
        public DateTime CreatedAt { get; set; }
        public bool IsActive { get; set; }
    }

    // Class with nullable types
    public class Product
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string? Description { get; set; }
        public decimal? Price { get; set; }
        public int? CategoryId { get; set; }
        public DateTime? DiscountedUntil { get; set; }
    }

    // Class with collections
    public class Order
    {
        public int Id { get; set; }
        public string OrderNumber { get; set; }
        public List<string> Items { get; set; }
        public List<int> Quantities { get; set; }
        public Dictionary<string, string> Metadata { get; set; }
        public string[] Tags { get; set; }
    }

    // Class with inheritance
    public class AdminUser : User
    {
        public string Role { get; set; }
        public List<string> Permissions { get; set; }
        public DateTime LastLogin { get; set; }
    }

    // Complex types
    public class ApiResponse
    {
        public int StatusCode { get; set; }
        public string Message { get; set; }
        public bool Success { get; set; }
        public List<string> Errors { get; set; }
        public Dictionary<string, object> Data { get; set; }
    }

    // Various .NET types
    public class SystemTypes
    {
        public Guid Id { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTimeOffset UpdatedAt { get; set; }
        public TimeSpan Duration { get; set; }
        public Uri Url { get; set; }
        public byte[] FileData { get; set; }
    }
}
