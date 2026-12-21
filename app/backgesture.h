#pragma once

#include <QObject>

// Android's predictive back gesture: while the user drags in from the edge the
// page follows the finger, and it only goes if the gesture is completed. Only
// Android 14 and later report the drag; elsewhere nothing is ever emitted and
// the back key keeps working as it did. See
// app/android/src/io/github/van_ess0/bustable/BackGesture.java.
class BackGesture : public QObject
{
    Q_OBJECT
    // Whether the app wants to take back: off on the first page, so that the
    // system can show its own animation of leaving the app.
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)

  public:
    explicit BackGesture(QObject *parent = nullptr);
    ~BackGesture() override;

    bool enabled() const { return m_enabled; }
    void setEnabled(bool enabled);

  signals:
    void enabledChanged();
    // edge: 0 for the left edge of the screen, 1 for the right.
    void started(int edge);
    void progressed(qreal progress, int edge);
    void cancelled();
    // Also sent without the other signals, by the back button.
    void invoked();

  private:
    bool m_enabled = false;
};
