#include <QFile>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlNetworkAccessManagerFactory>
#include <QQuickStyle>

#include "netguard.h"
#if defined(Q_OS_ANDROID) || defined(Q_OS_IOS)
#include "securevault.h"
#endif

namespace
{

class NetworkFactory : public QQmlNetworkAccessManagerFactory
{
  public:
    QNetworkAccessManager *create(QObject *parent) override
    {
        return new GuardedNetworkAccessManager(parent);
    }
};

// The licenses that have to accompany the app, shown on the Licenses page.
QString legalTexts()
{
    QString all;
    const auto names = {"THIRD_PARTY_NOTICES.md", "LICENSE", "licenses/LGPL-3.0.txt",
                        "licenses/GPL-3.0.txt", "licenses/Apache-2.0.txt"};
    for (const char *name : names) {
        QFile file(QStringLiteral(":/") + QLatin1String(name));
        if (file.open(QIODevice::ReadOnly))
            all += QString::fromUtf8(file.readAll()) + QStringLiteral("\n\n");
    }
    return all;
}

} // namespace

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("bustable"));
    app.setApplicationName(QStringLiteral("bustable"));
    app.setApplicationVersion(QStringLiteral(APP_VERSION));
#ifdef Q_OS_IOS
    QQuickStyle::setStyle(QStringLiteral("iOS"));
#else
    QQuickStyle::setStyle(QStringLiteral("Material"));
#endif

    NetworkFactory network;
    // Desktop builds are for development and have no encrypted store.
    QObject *vault = nullptr;
#if defined(Q_OS_ANDROID) || defined(Q_OS_IOS)
    SecureVault secureVault;
    vault = &secureVault;
#endif
    QQmlApplicationEngine engine;
    engine.setNetworkAccessManagerFactory(&network);
    engine.rootContext()->setContextProperty(QStringLiteral("legalTexts"), legalTexts());
    engine.rootContext()->setContextProperty(QStringLiteral("secureVault"), vault);
    engine.load(QUrl(QStringLiteral("qrc:/app/qml/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
