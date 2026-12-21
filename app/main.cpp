#include <QFile>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlNetworkAccessManagerFactory>
#include <QQuickStyle>
#include <QVariantMap>

#include "backgesture.h"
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

// The licenses that have to accompany the app, keyed for the Licenses page.
QVariantMap legalTexts()
{
    QVariantMap texts;
    const struct {
        const char *id;
        const char *path;
    } files[] = {
        {"notices", "THIRD_PARTY_NOTICES.md"}, {"mit", "LICENSE"},
        {"lgpl", "licenses/LGPL-3.0.txt"},     {"gpl", "licenses/GPL-3.0.txt"},
        {"apache", "licenses/Apache-2.0.txt"},
    };
    for (const auto &file : files) {
        QFile input(QStringLiteral(":/") + QLatin1String(file.path));
        if (input.open(QIODevice::ReadOnly))
            texts.insert(QLatin1String(file.id), QString::fromUtf8(input.readAll()));
    }
    return texts;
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
    BackGesture backGesture;
    QQmlApplicationEngine engine;
    engine.setNetworkAccessManagerFactory(&network);
    engine.rootContext()->setContextProperty(QStringLiteral("legalTexts"), legalTexts());
    engine.rootContext()->setContextProperty(QStringLiteral("secureVault"), vault);
    engine.rootContext()->setContextProperty(QStringLiteral("backGesture"), &backGesture);
    engine.load(QUrl(QStringLiteral("qrc:/app/qml/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
