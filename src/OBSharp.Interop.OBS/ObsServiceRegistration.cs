using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace OBSharp.Interop.OBS;

public static unsafe partial class Obs
{
    public static void RegisterSource(in SourceInfo info)
        => obs_register_source_s(in info, (nuint)Unsafe.SizeOf<SourceInfo>());


    public static void RegisterEncoder(in EncoderInfo info)
        => obs_register_encoder_s(in info, (nuint)Unsafe.SizeOf<EncoderInfo>());


    public static void RegisterOutput(in OutputInfo info)
        => obs_register_output_s(in info, (nuint)Unsafe.SizeOf<OutputInfo>());


    public static void RegisterService(in ServiceInfo info)
        => obs_register_service_s(in info, (nuint)Unsafe.SizeOf<ServiceInfo>());

    public static void SetHotkeysTranslations(in HotkeysTranslations translations)
        => obs_hotkeys_set_translations_s(in translations, (nuint)Unsafe.SizeOf<HotkeysTranslations>());

    [LibraryImport("obs", EntryPoint = "obs_register_source_s")]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    private static partial void obs_register_source_s(in SourceInfo info, nuint size);

    [LibraryImport("obs", EntryPoint = "obs_register_encoder_s")]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    private static partial void obs_register_encoder_s(in EncoderInfo info, nuint size);

    [LibraryImport("obs", EntryPoint = "obs_register_output_s")]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    private static partial void obs_register_output_s(in OutputInfo info, nuint size);

    [LibraryImport("obs", EntryPoint = "obs_register_service_s")]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    private static partial void obs_register_service_s(in ServiceInfo info, nuint size);

    [LibraryImport("obs", EntryPoint = "obs_hotkeys_set_translations_s")]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    private static partial void obs_hotkeys_set_translations_s(in HotkeysTranslations translations, nuint size);
}
