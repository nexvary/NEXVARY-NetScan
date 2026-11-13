namespace NEXVARY.NetScan.Services;

public static class CompanyLinks
{
    // Social URLs verified against NEXVARY-Web-Platform/resources/views/public/layout.blade.php.
    public const string Website = "https://nexvary.com/";
    public const string Email = "mailto:Info@nexvary.com";
    public const string Facebook = "https://www.facebook.com/share/14p9krEn5ij/";
    public const string YouTube = "https://www.youtube.com/@NexvaryInc";
    public const string X = "https://x.com/Nexvary";
    public const string GitHub = "https://github.com/nexvary";
    public const string IconsAttribution = "https://icons8.com/";

    public static bool IsAllowed(string target) => target is Website or Email or Facebook or YouTube or X or GitHub or IconsAttribution;
}
