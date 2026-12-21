#include "backgesture.h"

#ifdef Q_OS_ANDROID
#include <QCoreApplication>
#include <QJniEnvironment>
#include <QJniObject>
#include <QMetaObject>
#endif

#ifdef Q_OS_ANDROID
namespace
{
const char *const javaClass = "io/github/van_ess0/bustable/BackGesture";
BackGesture *instance = nullptr;

// Called by BackGesture.java on Android's thread; kind is 0 for started, 1 for
// progressed, 2 for cancelled and 3 for invoked.
void onEvent(JNIEnv *, jclass, jint kind, jfloat progress, jint edge)
{
    BackGesture *gesture = instance;
    if (!gesture)
        return;
    QMetaObject::invokeMethod(
        gesture,
        [gesture, kind, progress, edge] {
            switch (kind) {
            case 0:
                emit gesture->started(edge);
                break;
            case 1:
                emit gesture->progressed(progress, edge);
                break;
            case 2:
                emit gesture->cancelled();
                break;
            default:
                emit gesture->invoked();
                break;
            }
        },
        Qt::QueuedConnection);
}
} // namespace
#endif

BackGesture::BackGesture(QObject *parent) : QObject(parent)
{
#ifdef Q_OS_ANDROID
    instance = this;
    const JNINativeMethod methods[] = {
        {"nativeEvent", "(IFI)V", reinterpret_cast<void *>(onEvent)}};
    QJniEnvironment env;
    env.registerNativeMethods(javaClass, methods, 1);
#endif
}

BackGesture::~BackGesture()
{
#ifdef Q_OS_ANDROID
    instance = nullptr;
    setEnabled(false);
#endif
}

void BackGesture::setEnabled(bool enabled)
{
    if (m_enabled == enabled)
        return;
    m_enabled = enabled;
#ifdef Q_OS_ANDROID
    const QJniObject context = QNativeInterface::QAndroidApplication::context();
    QJniObject::callStaticMethod<void>(javaClass, "setEnabled", "(Landroid/content/Context;Z)V",
                                       context.object(), jboolean(enabled));
#endif
    emit enabledChanged();
}
