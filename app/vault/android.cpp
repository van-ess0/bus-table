// SecureVault on Android: see app/android/src/io/github/van_ess0/bustable/Vault.java.
#include <QCoreApplication>
#include <QJniObject>

#include "securevault.h"

namespace
{
const char *const javaClass = "io/github/van_ess0/bustable/Vault";
} // namespace

QString SecureVault::read(const QString &name)
{
    const QJniObject context = QNativeInterface::QAndroidApplication::context();
    return QJniObject::callStaticObjectMethod(
               javaClass, "read", "(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;",
               context.object(), QJniObject::fromString(name).object<jstring>())
        .toString();
}

bool SecureVault::write(const QString &name, const QString &text)
{
    const QJniObject context = QNativeInterface::QAndroidApplication::context();
    return QJniObject::callStaticMethod<jboolean>(
        javaClass, "write", "(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Z",
        context.object(), QJniObject::fromString(name).object<jstring>(),
        QJniObject::fromString(text).object<jstring>());
}
