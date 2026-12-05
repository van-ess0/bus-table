// SecureVault on iOS: generic password items in the Keychain, readable while the
// device is unlocked and never copied to another device.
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

bool SecureVault::write(const QString &name, const QString &text)
{
    const CFDataRef data = text.toUtf8().toCFData();
    const CFMutableDictionaryRef query = item(name);
    const CFMutableDictionaryRef changes = CFDictionaryCreateMutable(
        kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(changes, kSecValueData, data);
    CFDictionarySetValue(changes, kSecAttrAccessible, kSecAttrAccessibleWhenUnlockedThisDeviceOnly);
    OSStatus status = SecItemUpdate(query, changes);
    if (status == errSecItemNotFound) {
        CFDictionarySetValue(query, kSecValueData, data);
        CFDictionarySetValue(query, kSecAttrAccessible,
                             kSecAttrAccessibleWhenUnlockedThisDeviceOnly);
        status = SecItemAdd(query, nullptr);
    }
    CFRelease(changes);
    CFRelease(query);
    CFRelease(data);
    if (status != errSecSuccess)
        qWarning("Keychain: cannot store an account (%d)", int(status));
    return status == errSecSuccess;
}
