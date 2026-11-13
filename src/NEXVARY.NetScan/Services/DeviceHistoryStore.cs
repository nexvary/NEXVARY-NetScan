using System.IO;
using System.Text.Json;
using NEXVARY.NetScan.Models;

namespace NEXVARY.NetScan.Services;

public sealed class DeviceHistoryStore
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true,
        PropertyNameCaseInsensitive = true
    };

    private readonly string _filePath;

    public DeviceHistoryStore(string? filePath = null)
    {
        _filePath = filePath ?? Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "NEXVARY",
            "NetScan",
            "device-history.json");
    }

    public IReadOnlyList<DeviceHistoryEntry> Load()
    {
        try
        {
            if (!File.Exists(_filePath))
                return Array.Empty<DeviceHistoryEntry>();

            if (new FileInfo(_filePath).Length > 16 * 1024 * 1024)
                throw new InvalidDataException("سجل الأجهزة أكبر من الحد المسموح؛ لم يتم تغييره.");
            string json = File.ReadAllText(_filePath);
            var entries = JsonSerializer.Deserialize<List<DeviceHistoryEntry>>(json, JsonOptions);
            if (entries is null || entries.Any(e => e is null || string.IsNullOrWhiteSpace(e.Key) || e.NetworkId is null))
                throw new InvalidDataException("بنية سجل الأجهزة غير صالحة؛ لم يتم تغييره.");
            return entries;
        }
        catch (JsonException ex)
        {
            throw new InvalidDataException("تعذر قراءة سجل الأجهزة؛ احتُفظ بالملف دون استبداله. يمكنك نسخه احتياطيًا أو مسحه صراحةً.", ex);
        }
    }

    public IReadOnlyList<DeviceHistoryEntry> Merge(IEnumerable<DeviceInfo> discovered, DateTimeOffset now,
        string networkId = "", string networkLabel = "سجل سابق — شبكة غير محددة")
    {
        var entries = Load().GroupBy(x => x.Key, StringComparer.OrdinalIgnoreCase).ToDictionary(x => x.Key, x => x.OrderByDescending(e => e.LastSeenUtc).First(), StringComparer.OrdinalIgnoreCase);
        foreach (var entry in entries.Values)
            entry.IsOnline = false;

        foreach (var device in discovered.Where(d => d.Status == "متصل"))
        {
            string prefix = networkId.Length == 0 ? "" : "network:" + networkId + ":";
            string key = prefix + BuildKey(device);
            if (!entries.ContainsKey(key) && NetworkScanner.NormalizeMac(device.MacAddress) is not null && entries.Remove(prefix + "ip:" + device.Ip, out var unresolved))
            {
                unresolved.Key = key;
                entries[key] = unresolved;
            }
            if (!entries.TryGetValue(key, out var entry))
            {
                entry = new DeviceHistoryEntry
                {
                    Key = key,
                    FirstSeenUtc = now
                };
                entries[key] = entry;
            }

            entry.Ip = device.Ip;
            entry.NetworkId = networkId;
            entry.NetworkLabel = networkLabel;
            entry.MacAddress = device.MacAddress;
            entry.DnsServer = device.DnsServer;
            entry.HostName = device.HostName;
            entry.Vendor = device.Vendor;
            entry.DeviceType = device.DeviceType;
            entry.IconKind = device.IconKind;
            entry.LastSeenUtc = now;
            entry.IsOnline = true;
        }

        var result = entries.Values
            .OrderByDescending(x => x.IsOnline)
            .ThenByDescending(x => x.LastSeenUtc)
            .ToList();

        Save(result);
        return result;
    }

    public void Clear()
    {
        if (File.Exists(_filePath)) File.Delete(_filePath);
    }

    private void Save(IReadOnlyList<DeviceHistoryEntry> entries)
    {
        string? directory = Path.GetDirectoryName(_filePath);
        if (!string.IsNullOrWhiteSpace(directory))
            Directory.CreateDirectory(directory);

        string tempPath = _filePath + "." + Guid.NewGuid().ToString("N") + ".tmp";
        try
        {
            string json = JsonSerializer.Serialize(entries, JsonOptions);
            if (System.Text.Encoding.UTF8.GetByteCount(json) > 16 * 1024 * 1024)
                throw new InvalidDataException("وصل سجل الأجهزة إلى الحد المسموح؛ احتُفظ بالسجل السابق.");
            File.WriteAllText(tempPath, json);
            File.Move(tempPath, _filePath, true);
        }
        finally { if (File.Exists(tempPath)) File.Delete(tempPath); }
    }

    private static string BuildKey(DeviceInfo device)
    {
        if (NetworkScanner.NormalizeMac(device.MacAddress) is { } mac)
            return "mac:" + mac.Replace(":", string.Empty);

        return "ip:" + device.Ip;
    }
}

