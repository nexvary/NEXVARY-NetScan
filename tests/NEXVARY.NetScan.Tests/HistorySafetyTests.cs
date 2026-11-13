using System.IO;
using System.Net;
using NEXVARY.NetScan.Models;
using NEXVARY.NetScan.Services;
using Xunit;

namespace NEXVARY.NetScan.Tests;

public sealed class HistorySafetyTests
{
    [Theory]
    [InlineData("{broken")]
    [InlineData("null")]
    [InlineData("[null]")]
    [InlineData("[{\"Key\":\"\"}]")]
    public void CorruptHistoryCannotBeSilentlyOverwritten(string original)
    {
        string path = Path.Combine(Path.GetTempPath(), Guid.NewGuid() + ".json");
        try
        {
            File.WriteAllText(path, original);
            var store = new DeviceHistoryStore(path);
            Assert.Throws<InvalidDataException>(() => store.Merge([Device()], DateTimeOffset.UtcNow));
            Assert.Equal(original, File.ReadAllText(path));
            store.Clear();
            Assert.Empty(store.Load());
        }
        finally { File.Delete(path); }
    }

    [Fact]
    public void NetworkScopesKeepSameAddressSeparateAndPreserveLegacyRecords()
    {
        string path = Path.Combine(Path.GetTempPath(), Guid.NewGuid() + ".json");
        try
        {
            var store = new DeviceHistoryStore(path);
            var time = DateTimeOffset.UtcNow;
            store.Merge([Device()], time);
            store.Merge([Device()], time.AddMinutes(1), "network-a", "A");
            store.Merge([Device()], time.AddMinutes(2), "network-b", "B");
            var records = store.Merge([Device()], time.AddMinutes(3), "network-a", "A");
            Assert.Equal(3, records.Count);
            Assert.Equal(time, Assert.Single(records, e => e.NetworkId == "").FirstSeenUtc);
            var a = Assert.Single(records, e => e.NetworkId == "network-a");
            Assert.Equal(time.AddMinutes(1), a.FirstSeenUtc);
            Assert.Equal(time.AddMinutes(3), a.LastSeenUtc);
            Assert.True(a.IsOnline);
            Assert.False(Assert.Single(records, e => e.NetworkId == "network-b").IsOnline);
        }
        finally { File.Delete(path); }
    }

    [Fact]
    public void GatewayFingerprintDistinguishesNetworksAndMissingFingerprintNeverJoinsScans()
    {
        var context = new NetworkContext("test", 1, IPAddress.Parse("192.168.1.10"), IPAddress.Parse("255.255.255.0"),
            IPAddress.Parse("192.168.1.1"), [], "192.168.1.0/24", AdapterId: "adapter");
        var a = new DeviceInfo { IpAddress = IPAddress.Parse("192.168.1.1"), MacAddress = "4C:5E:0C:11:22:33", IsGateway = true };
        var b = new DeviceInfo { IpAddress = IPAddress.Parse("192.168.1.1"), MacAddress = "4C:5E:0C:44:55:66", IsGateway = true };
        Assert.Equal(NetworkScanner.BuildNetworkIdentity(context, [a]), NetworkScanner.BuildNetworkIdentity(context, [a]));
        Assert.NotEqual(NetworkScanner.BuildNetworkIdentity(context, [a]), NetworkScanner.BuildNetworkIdentity(context, [b]));
        Assert.NotEqual(NetworkScanner.BuildNetworkIdentity(context, []), NetworkScanner.BuildNetworkIdentity(context, []));
    }

    [Theory]
    [InlineData("https://example.com/")]
    [InlineData("file:///C:/Windows/System32/cmd.exe")]
    [InlineData("javascript:alert(1)")]
    [InlineData("https://nexvary.com.evil.invalid/")]
    public void ExternalNavigationRejectsUnlistedDestinations(string url) => Assert.False(CompanyLinks.IsAllowed(url));

    [Fact]
    public void CompanyEmailUsesRequestedMailbox() => Assert.Equal("mailto:Info@nexvary.com", CompanyLinks.Email);

    private static DeviceInfo Device() => new() { IpAddress = IPAddress.Parse("192.168.1.1"), MacAddress = "4C:5E:0C:11:22:33" };
}
