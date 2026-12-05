// SecureVault on iOS: generic password items in the Keychain, never copied to
// another device. They live in the app group that the home screen widget shares
// (see app/ios/widget/Shared.swift), and the widget may load while the device is
// locked, so they are readable once it was unlocked after starting.
#include <QByteArray>
#include <QtDebug>

#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>

#include "securevault.h"

namespace
{

// The attributes that identify one account. The caller releases the result.
CFMutableDictionaryRef item(const QString &name)
{
    CFMutableDictionaryRef query = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(query, kSecClass, kSecClassGenericPassword);
    CFDictionarySetValue(query, kSecAttrService, CFSTR("io.github.van-ess0.bustable"));
    const CFStringRef account = name.toCFString();
    CFDictionarySetValue(query, kSecAttrAccount, account);
    CFRelease(account);
    return query;
}

} // namespace

QString SecureVault::read(const QString &name)
{
    const CFMutableDictionaryRef query = item(name);
    CFDictionarySetValue(query, kSecReturnData, kCFBooleanTrue);
    CFDictionarySetValue(query, kSecMatchLimit, kSecMatchLimitOne);
    CFTypeRef found = nullptr;
    const OSStatus status = SecItemCopyMatching(query, &found);
    CFRelease(query);
    if (status != errSecSuccess) {
        if (status != errSecItemNotFound)
            qWarning("Keychain: cannot read an account (%d)", int(status));
        return QString();
    }
    const QString text = QString::fromUtf8(QByteArray::fromCFData(static_cast<CFDataRef>(found)));
    CFRelease(found);
    return text;
}

namespace
{

// Stores the item with the given attributes, new or not.
OSStatus put(const QString &name, CFDataRef data, bool shared)
{
    const CFMutableDictionaryRef query = item(name);
    const CFMutableDictionaryRef changes = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(changes, kSecValueData, data);
    CFDictionarySetValue(changes, kSecAttrAccessible,
                         kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly);
    const CFStringRef group = QStringLiteral(APP_GROUP).toCFString();
    if (shared)
        CFDictionarySetValue(changes, kSecAttrAccessGroup, group);
    OSStatus status = SecItemUpdate(query, changes);
    if (status == errSecItemNotFound) {
        CFDictionarySetValue(query, kSecValueData, data);
        CFDictionarySetValue(query, kSecAttrAccessible,
                             kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly);
        if (shared)
            CFDictionarySetValue(query, kSecAttrAccessGroup, group);
        status = SecItemAdd(query, nullptr);
    }
    CFRelease(group);
    CFRelease(changes);
    CFRelease(query);
    return status;
}

} // namespace

bool SecureVault::write(const QString &name, const QString &text)
{
    const CFDataRef data = text.toUtf8().toCFData();
    OSStatus status = put(name, data, true);
    // Signed without the app group: the app works, the widget sees nothing.
    if (status == errSecMissingEntitlement)
        status = put(name, data, false);
    CFRelease(data);
    if (status != errSecSuccess)
        qWarning("Keychain: cannot store an account (%d)", int(status));
    return status == errSecSuccess;
}
